#!/usr/bin/env python3
"""Bridge between ui-design-principles-auditor and color-contrast-auditor (v2.9.2).

Loads references/contrast-contract.schema.json, validates RequestEnvelope /
ContractRecord against JSON Schema + Business Rules, normalizes RGBA/ARGB,
applies WCAG 2.2 / WCAG2ICT unit conversion for large text (pt vs px/dp/sp),
samples gradient stops to find worst-case contrast, rejects unresolved solid
background alpha, composites alpha_stack layers, and verifies tool version.
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

SKILL_DIR = Path(__file__).resolve().parents[1]
SCHEMA_PATH = SKILL_DIR / "references" / "contrast-contract.schema.json"
CONTRAST_SKILL_DIR = Path(__file__).resolve().parents[2] / "color-contrast-auditor"
CONTRAST_SCRIPT = CONTRAST_SKILL_DIR / "scripts" / "check_contrast.py"
CONTRAST_SKILL_MD = CONTRAST_SKILL_DIR / "SKILL.md"


def _load_schema() -> Dict[str, Any]:
    return json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))


def _type_matches(value: Any, expected: str) -> bool:
    if expected == "null":
        return value is None
    if expected == "boolean":
        return isinstance(value, bool)
    if expected == "number":
        return isinstance(value, (int, float)) and not isinstance(value, bool)
    if expected == "string":
        return isinstance(value, str)
    if expected == "array":
        return isinstance(value, list)
    if expected == "object":
        return isinstance(value, dict)
    return False


def validate_against_schema(
    instance: Any,
    subschema: Dict[str, Any],
    root_schema: Dict[str, Any],
    path: str = "$",
) -> List[str]:
    """Validate a JSON value against a JSON Schema subset loaded from disk."""
    errors: List[str] = []

    if "$ref" in subschema:
        ref = subschema["$ref"]
        if ref.startswith("#/$defs/"):
            def_name = ref.split("/", 2)[2]
            subschema = root_schema["$defs"][def_name]

    expected_type = subschema.get("type")
    if expected_type is not None:
        allowed = expected_type if isinstance(expected_type, list) else [expected_type]
        if not any(_type_matches(instance, t) for t in allowed):
            errors.append(f"{path}: expected type {allowed}, got {type(instance).__name__}")
            return errors

    if instance is None:
        if "enum" in subschema and None not in subschema["enum"]:
            errors.append(f"{path}: null is not in enum {subschema['enum']}")
        return errors

    if "const" in subschema and instance != subschema["const"]:
        errors.append(f"{path}: expected const {subschema['const']!r}, got {instance!r}")

    if "enum" in subschema and instance not in subschema["enum"]:
        errors.append(f"{path}: value {instance!r} not in enum {subschema['enum']}")

    if isinstance(instance, str):
        if "minLength" in subschema and len(instance) < subschema["minLength"]:
            errors.append(f"{path}: string length < {subschema['minLength']}")
        if "pattern" in subschema and not re.match(subschema["pattern"], instance):
            errors.append(f"{path}: string {instance!r} does not match pattern")

    if isinstance(instance, (int, float)) and not isinstance(instance, bool):
        if "minimum" in subschema and instance < subschema["minimum"]:
            errors.append(f"{path}: value {instance} < minimum {subschema['minimum']}")
        if "maximum" in subschema and instance > subschema["maximum"]:
            errors.append(f"{path}: value {instance} > maximum {subschema['maximum']}")

    if isinstance(instance, list):
        if "minItems" in subschema and len(instance) < subschema["minItems"]:
            errors.append(f"{path}: array length < {subschema['minItems']}")
        item_schema = subschema.get("items")
        if item_schema:
            for idx, item in enumerate(instance):
                errors.extend(validate_against_schema(item, item_schema, root_schema, f"{path}[{idx}]"))

    if isinstance(instance, dict):
        for req_key in subschema.get("required", []):
            if req_key not in instance:
                errors.append(f"{path}: missing required property '{req_key}'")
        props = subschema.get("properties", {})
        if subschema.get("additionalProperties") is False:
            for k in instance:
                if k not in props:
                    errors.append(f"{path}: unexpected additional property '{k}'")
        for k, v in instance.items():
            if k in props:
                errors.extend(validate_against_schema(v, props[k], root_schema, f"{path}.{k}"))

    return errors


def _is_large_from_font_metrics(
    font_size: Any, unit: Any, is_bold: bool
) -> Optional[bool]:
    """Compute WCAG large-text status from measurable font metrics, or None if unavailable."""
    if font_size is None or unit is None:
        return None
    if unit == "pt":
        css_px = float(font_size) * (4.0 / 3.0)
    elif unit in ("px", "dp", "sp"):
        css_px = float(font_size)
    else:
        return None
    return (css_px >= (14.0 * 4.0 / 3.0) - 1e-9) if is_bold else (css_px >= 24.0 - 1e-9)


def validate_request_consistency(req: Dict[str, Any]) -> List[str]:
    """Ensure element_role and typography.is_large_text do not contradict measurable font metrics."""
    errors: List[str] = []
    typo = req.get("typography") or {}
    size = typo.get("font_size")
    unit = typo.get("unit")
    is_bold = bool(typo.get("is_bold"))
    measured = _is_large_from_font_metrics(size, unit, is_bold)
    if measured is None:
        return errors

    role = req.get("element_role")
    if role == "large_text" and not measured:
        errors.append(
            f"BusinessRule: element_role='large_text' contradicts measurable typography "
            f"({size}{unit}, is_bold={is_bold})."
        )
    if typo.get("is_large_text") is not None and bool(typo["is_large_text"]) != measured:
        errors.append(
            f"BusinessRule: typography.is_large_text={bool(typo['is_large_text'])} contradicts "
            f"measurable typography ({size}{unit}, is_bold={is_bold})."
        )
    return errors


def validate_response_business_rules(req: Dict[str, Any], resp: Dict[str, Any]) -> List[str]:
    """Enforce logical consistency across response fields and request role."""
    errors: List[str] = validate_request_consistency(req)
    status = resp.get("status")
    ratio = resp.get("contrast_ratio")
    err_code = resp.get("error_code")
    sc = resp.get("success_criteria") or {}
    sc_143 = sc.get("SC_1_4_3_contrast_minimum")
    sc_1411 = sc.get("SC_1_4_11_non_text_contrast")
    role = req.get("element_role")

    if status == "error":
        if ratio is not None:
            errors.append("BusinessRule: status='error' must have contrast_ratio=null.")
        if err_code is None:
            errors.append("BusinessRule: status='error' must provide a non-null error_code.")
        if sc_143 != "not_applicable" or sc_1411 != "not_applicable":
            errors.append("BusinessRule: status='error' must mark all success_criteria as 'not_applicable'.")
    elif status in ("pass", "fail"):
        if not isinstance(ratio, (int, float)) or isinstance(ratio, bool):
            errors.append(f"BusinessRule: status='{status}' must provide a numeric contrast_ratio.")
        else:
            ratio = float(ratio)
            if ratio < 1.0 or ratio > 21.0:
                errors.append("BusinessRule: contrast_ratio must be between 1.0 and 21.0.")
        if err_code is not None:
            errors.append(f"BusinessRule: status='{status}' must have error_code=null.")
        if role in ("normal_text", "large_text"):
            if isinstance(ratio, (int, float)) and not isinstance(ratio, bool):
                threshold = 3.0 if is_wcag_large_text(req) else 4.5
                calculated_status = "pass" if float(ratio) >= threshold else "fail"
                if status != calculated_status:
                    errors.append(
                        f"BusinessRule: status='{status}' contradicts contrast_ratio={float(ratio):g}; "
                        f"expected '{calculated_status}' with threshold {threshold:g}:1."
                    )
            if sc_143 != status or sc_1411 != "not_applicable":
                errors.append(
                    f"BusinessRule: role='{role}' with status='{status}' requires SC_1_4_3='{status}' and SC_1_4_11='not_applicable'."
                )
        elif role in ("ui_component", "graphical_object"):
            if isinstance(ratio, (int, float)) and not isinstance(ratio, bool):
                calculated_status = "pass" if float(ratio) >= 3.0 else "fail"
                if status != calculated_status:
                    errors.append(
                        f"BusinessRule: status='{status}' contradicts contrast_ratio={float(ratio):g}; "
                        f"expected '{calculated_status}' with threshold 3:1."
                    )
            if sc_1411 != status or sc_143 != "not_applicable":
                errors.append(
                    f"BusinessRule: role='{role}' with status='{status}' requires SC_1_4_11='{status}' and SC_1_4_3='not_applicable'."
                )

    return errors


def parse_color_to_rgba(value: str, display_context: str = "flutter") -> Tuple[int, int, int, float]:
    """Parse #RGB, #RRGGBB, 0xAARRGGBB, #RRGGBBAA (web), or #AARRGGBB (non-web) to (R, G, B, A)."""
    raw = value.strip()
    is_0x = raw.lower().startswith("0x")
    hex_str = raw[2:] if is_0x else raw[1:] if raw.startswith("#") else raw

    if len(hex_str) == 3:
        r, g, b = (int(c * 2, 16) for c in hex_str)
        return r, g, b, 1.0
    if len(hex_str) == 6:
        return int(hex_str[0:2], 16), int(hex_str[2:4], 16), int(hex_str[4:6], 16), 1.0
    if len(hex_str) == 8:
        if not is_0x and display_context == "web":
            r = int(hex_str[0:2], 16)
            g = int(hex_str[2:4], 16)
            b = int(hex_str[4:6], 16)
            a = int(hex_str[6:8], 16) / 255.0
            return r, g, b, a
        a = int(hex_str[0:2], 16) / 255.0
        r = int(hex_str[2:4], 16)
        g = int(hex_str[4:6], 16)
        b = int(hex_str[6:8], 16)
        return r, g, b, a

    raise ValueError(f"Unsupported color format: {value!r}")


def rgba_to_argb_hex(rgba: Tuple[int, int, int, float]) -> str:
    """Convert (R, G, B, A) into #RRGGBB (if opaque) or #AARRGGBB for check_contrast.py."""
    r, g, b, a = rgba
    if a >= 0.999:
        return f"#{r:02X}{g:02X}{b:02X}"
    a_byte = max(0, min(255, round(a * 255.0)))
    return f"#{a_byte:02X}{r:02X}{g:02X}{b:02X}"


def is_wcag_large_text(req: Dict[str, Any]) -> bool:
    """Classify the platform's rendered base font size without applying user scaling.

    WCAG large-text thresholds apply to the text as presented before platform
    user-preference scaling.  Thus dp/sp are baseline density-independent
    units, pt uses 4/3 CSS px, and optional user-scale fields are informational
    only and must not change the WCAG threshold classification.

    When measurable font_size and unit are present, they take precedence over
    caller-supplied role/flag overrides.
    """
    typo = req.get("typography") or {}
    measured = _is_large_from_font_metrics(
        typo.get("font_size"), typo.get("unit"), bool(typo.get("is_bold"))
    )
    if measured is not None:
        return measured

    if req.get("element_role") == "large_text":
        return True
    if typo.get("is_large_text") is not None:
        return bool(typo["is_large_text"])
    return False


def _linearize(c8: float) -> float:
    c = c8 / 255.0
    return (c / 12.92) if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def _approx_contrast_ratio(fg_rgba: Tuple[int, int, int, float], bg_rgb: Tuple[float, float, float]) -> float:
    fa = fg_rgba[3]
    fr = fa * fg_rgba[0] + (1.0 - fa) * bg_rgb[0]
    fg = fa * fg_rgba[1] + (1.0 - fa) * bg_rgb[1]
    fb = fa * fg_rgba[2] + (1.0 - fa) * bg_rgb[2]
    l1 = 0.2126 * _linearize(fr) + 0.7152 * _linearize(fg) + 0.0722 * _linearize(fb)
    l2 = 0.2126 * _linearize(bg_rgb[0]) + 0.7152 * _linearize(bg_rgb[1]) + 0.0722 * _linearize(bg_rgb[2])
    return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)


def _point_on_any_rgb_segment(
    pt: Tuple[float, float, float],
    segments: List[Tuple[Tuple[float, float, float], Tuple[float, float, float]]],
    tol: float = 1.5,
) -> bool:
    """Return True if pt lies within `tol` Euclidean RGB units of any segment [a, b]."""
    tol_sq = tol * tol
    for a, b in segments:
        dx, dy, dz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
        len_sq = dx * dx + dy * dy + dz * dz
        if len_sq <= 1e-9:
            t = 0.0
        else:
            t = ((pt[0] - a[0]) * dx + (pt[1] - a[1]) * dy + (pt[2] - a[2]) * dz) / len_sq
            t = max(0.0, min(1.0, t))
        px = a[0] + t * dx
        py = a[1] + t * dy
        pz = a[2] + t * dz
        dist_sq = (pt[0] - px) ** 2 + (pt[1] - py) ** 2 + (pt[2] - pz) ** 2
        if dist_sq <= tol_sq:
            return True
    return False


def _resolve_gradient_worst_color(
    spec: Dict[str, Any], fg_hex: str, display_context: str
) -> Tuple[Optional[str], Optional[str]]:
    if spec.get("gradient_type") != "linear":
        # Radial and sweep gradients require 2D center/radius/angle geometry not
        # representable by 1D stop offsets; require external E3+E4 verification.
        return None, "E_GRADIENT_UNBOUNDED"

    stops = sorted(spec.get("stops") or [], key=lambda s: float(s["offset"]))
    if len(stops) < 2:
        return None, "E_GRADIENT_UNBOUNDED"

    for stop in stops:
        stop_offset = float(stop["offset"])
        if stop_offset < 0.0 or stop_offset > 1.0:
            return None, "E_GRADIENT_UNBOUNDED"

    fg_rgba = parse_color_to_rgba(fg_hex, display_context)
    candidates: List[Tuple[float, float, float]] = []
    segment_ranges: List[Tuple[Tuple[float, float, float], Tuple[float, float, float]]] = []

    start_t = 0.0
    end_t = 1.0
    bbox = spec.get("text_bounding_box")
    if isinstance(bbox, dict):
        for key in ("offset_start", "start_offset", "start"):
            if key in bbox:
                start_t = max(0.0, min(1.0, float(bbox[key])))
                break
        for key in ("offset_end", "end_offset", "end"):
            if key in bbox:
                end_t = max(start_t, min(1.0, float(bbox[key])))
                break
    elif isinstance(bbox, str):
        offsets = re.findall(r"(?:0(?:\.\d+)?|1(?:\.0+)?)", bbox)
        if len(offsets) >= 2:
            start_t = max(0.0, min(1.0, float(offsets[0])))
            end_t = max(start_t, min(1.0, float(offsets[-1])))

    for idx in range(len(stops) - 1):
        c1 = parse_color_to_rgba(stops[idx]["color"], display_context)
        c2 = parse_color_to_rgba(stops[idx + 1]["color"], display_context)
        if c1[3] < 0.999 or c2[3] < 0.999:
            return None, "E_GRADIENT_UNBOUNDED"
        segment_start = float(stops[idx]["offset"])
        segment_end = float(stops[idx + 1]["offset"])
        segment_span = segment_end - segment_start
        if segment_span <= 0.0:
            continue

        overlap_start = max(start_t, segment_start)
        overlap_end = min(end_t, segment_end)
        if overlap_end < overlap_start:
            continue

        local_a = (overlap_start - segment_start) / segment_span
        local_b = (overlap_end - segment_start) / segment_span
        seg_a = (
            c1[0] + local_a * (c2[0] - c1[0]),
            c1[1] + local_a * (c2[1] - c1[1]),
            c1[2] + local_a * (c2[2] - c1[2]),
        )
        seg_b = (
            c1[0] + local_b * (c2[0] - c1[0]),
            c1[1] + local_b * (c2[1] - c1[1]),
            c1[2] + local_b * (c2[2] - c1[2]),
        )
        segment_ranges.append((seg_a, seg_b))

        for step in range(101):
            global_t = overlap_start + (overlap_end - overlap_start) * (step / 100.0)
            local_t = (global_t - segment_start) / segment_span
            candidates.append((
                c1[0] + local_t * (c2[0] - c1[0]),
                c1[1] + local_t * (c2[1] - c1[1]),
                c1[2] + local_t * (c2[2] - c1[2]),
            ))

    if not candidates:
        return None, "E_GRADIENT_UNBOUNDED"

    provided = spec.get("interpolated_worst_color")
    if provided:
        pc = parse_color_to_rgba(provided, display_context)
        if pc[3] >= 0.999:
            pc_rgb = (float(pc[0]), float(pc[1]), float(pc[2]))
            if _point_on_any_rgb_segment(pc_rgb, segment_ranges):
                candidates.append(pc_rgb)

    worst_rgb = min(candidates, key=lambda rgb: _approx_contrast_ratio(fg_rgba, rgb))
    return f"#{round(worst_rgb[0]):02X}{round(worst_rgb[1]):02X}{round(worst_rgb[2]):02X}", None


def composite_alpha_stack(
    layers: List[Dict[str, Any]], display_context: str = "flutter"
) -> Tuple[Optional[str], Optional[str]]:
    if not layers:
        return None, "E_DYNAMIC_BG"

    base_r, base_g, base_b, base_a = parse_color_to_rgba(layers[0]["color"], display_context)
    base_opacity = float(layers[0]["opacity"])
    if base_a * base_opacity < 0.999:
        return None, "E_DYNAMIC_BG"

    cur_r, cur_g, cur_b = float(base_r), float(base_g), float(base_b)
    for layer in layers[1:]:
        sr, sg, sb, sa = parse_color_to_rgba(layer["color"], display_context)
        alpha = max(0.0, min(1.0, sa * float(layer["opacity"])))
        cur_r = alpha * sr + (1.0 - alpha) * cur_r
        cur_g = alpha * sg + (1.0 - alpha) * cur_g
        cur_b = alpha * sb + (1.0 - alpha) * cur_b

    r_i = max(0, min(255, round(cur_r)))
    g_i = max(0, min(255, round(cur_g)))
    b_i = max(0, min(255, round(cur_b)))
    return f"#{r_i:02X}{g_i:02X}{b_i:02X}", None


def _get_contrast_tool_version() -> Tuple[Optional[str], Optional[str]]:
    if not CONTRAST_SCRIPT.exists() or not CONTRAST_SKILL_MD.exists():
        return None, "E_UNAVAILABLE"
    text = CONTRAST_SKILL_MD.read_text(encoding="utf-8")
    match = re.search(r"^version:\s*([0-9]+\.[0-9]+\.[0-9]+)", text, re.MULTILINE)
    if not match:
        return "unknown", "E_VERSION_MISMATCH"
    ver = match.group(1)
    major = int(ver.split(".", 1)[0])
    if major != 1:
        return ver, "E_VERSION_MISMATCH"
    return ver, None


def _error_response(code: str, tool_version: str = "color-contrast-auditor/unknown") -> Dict[str, Any]:
    return {
        "status": "error",
        "contrast_ratio": None,
        "success_criteria": {
            "SC_1_4_3_contrast_minimum": "not_applicable",
            "SC_1_4_11_non_text_contrast": "not_applicable",
        },
        "suggested_alternative": None,
        "evidence_type": "E4",
        "tool_version": tool_version,
        "error_code": code,
    }


def _resolve_background(bg: Dict[str, Any], fg_hex: str, display_context: str) -> Tuple[Optional[str], Optional[str]]:
    bg_type = bg.get("type")
    if bg_type == "solid":
        color = bg.get("solid_color")
        if not color:
            return None, "E_DYNAMIC_BG"
        rgba = parse_color_to_rgba(color, display_context)
        if rgba[3] < 0.999:
            return None, "E_DYNAMIC_BG"
        return rgba_to_argb_hex(rgba), None
    if bg_type == "alpha_stack":
        return composite_alpha_stack(bg.get("layers") or [], display_context)
    if bg_type == "gradient":
        return _resolve_gradient_worst_color(bg.get("gradient_spec") or {}, fg_hex, display_context)
    if bg_type == "image":
        region = bg.get("image_region") or {}
        color = region.get("sampled_worst_color")
        if not color:
            return None, "E_DYNAMIC_BG"
        rgba = parse_color_to_rgba(color, display_context)
        if rgba[3] < 0.999:
            return None, "E_DYNAMIC_BG"
        return rgba_to_argb_hex(rgba), None
    return None, "E_DYNAMIC_BG"


def evaluate_payload(payload: Dict[str, Any]) -> Tuple[Dict[str, Any], List[str]]:
    schema = _load_schema()
    if not isinstance(payload, dict) or "request" not in payload or set(payload.keys()) - {"request", "response"}:
        return {
            "request": payload,
            "response": _error_response("E_INVALID_REQUEST"),
        }, ["Payload must be a RequestEnvelope or ContractRecord matching contrast-contract.schema.json."]

    req = payload["request"]
    req_errors = validate_against_schema(req, {"$ref": "#/$defs/Request"}, schema, "$.request")
    req_errors.extend(validate_request_consistency(req))
    if req_errors:
        return {"request": req, "response": _error_response("E_INVALID_REQUEST")}, req_errors

    # If a ContractRecord (with response) is supplied, validate it as well
    if "response" in payload:
        existing_resp = payload["response"]
        resp_errs = validate_against_schema(existing_resp, {"$ref": "#/$defs/Response"}, schema, "$.response")
        resp_errs.extend(validate_response_business_rules(req, existing_resp))
        if resp_errs:
            return {"request": req, "response": existing_resp}, resp_errs

    tool_ver, ver_err = _get_contrast_tool_version()
    tool_label = f"color-contrast-auditor/{tool_ver or 'unavailable'}"
    if ver_err:
        return {"request": req, "response": _error_response(ver_err, tool_label)}, [f"External tool check failed: {ver_err}"]

    display_ctx = req["typography"]["display_context"]
    bg_color, err_code = _resolve_background(req["background"], req["foreground"], display_ctx)
    if err_code or not bg_color:
        resp = _error_response(err_code or "E_DYNAMIC_BG", tool_label)
        return {"request": req, "response": resp}, []

    fg_argb = rgba_to_argb_hex(parse_color_to_rgba(req["foreground"], display_ctx))
    proc = subprocess.run(
        [sys.executable, str(CONTRAST_SCRIPT), fg_argb, bg_color, "--json"],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        return {"request": req, "response": _error_response("E_UNAVAILABLE", tool_label)}, [proc.stderr.strip() or "Non-zero exit code"]

    try:
        data = json.loads(proc.stdout)
        ratio = float(data["contrast_ratio"])
    except (json.JSONDecodeError, KeyError, TypeError, ValueError) as exc:
        return {"request": req, "response": _error_response("E_UNAVAILABLE", tool_label)}, [f"Malformed external output: {exc}"]

    role = req["element_role"]
    large_text = is_wcag_large_text(req)

    if role in ("normal_text", "large_text"):
        sc_143 = "pass" if (ratio >= 3.0 if large_text else ratio >= 4.5) else "fail"
        sc_1411 = "not_applicable"
        overall = sc_143
    else:
        sc_143 = "not_applicable"
        sc_1411 = "pass" if ratio >= 3.0 else "fail"
        overall = sc_1411

    resp = {
        "status": overall,
        "contrast_ratio": ratio,
        "success_criteria": {
            "SC_1_4_3_contrast_minimum": sc_143,
            "SC_1_4_11_non_text_contrast": sc_1411,
        },
        "suggested_alternative": None,
        "evidence_type": "E4",
        "tool_version": tool_label,
        "error_code": None,
    }
    resp_errors = validate_against_schema(resp, {"$ref": "#/$defs/Response"}, schema, "$.response")
    resp_errors.extend(validate_response_business_rules(req, resp))
    return {"request": req, "response": resp}, resp_errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Execute contrast contract against color-contrast-auditor.")
    parser.add_argument("input_json", type=Path, help="Path to JSON file matching RequestEnvelope or ContractRecord")
    args = parser.parse_args()

    try:
        payload = json.loads(args.input_json.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        print(f"Error reading JSON: {exc}", file=sys.stderr)
        return 2

    result, errors = evaluate_payload(payload)
    print(json.dumps(result, ensure_ascii=False, indent=2))
    if errors:
        for err in errors:
            print(f"Schema/Validation error: {err}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
