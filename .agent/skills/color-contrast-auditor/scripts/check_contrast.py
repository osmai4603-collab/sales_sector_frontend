#!/usr/bin/env python3
"""Calculate WCAG 2.2 relative luminance and contrast ratio for two colors.

Supports #RGB, #RRGGBB, #AARRGGBB, and Dart 0xAARRGGBB formats.
If the foreground color has alpha < 1.0, it is alpha-composited over the
background color (which is assumed opaque) before computing contrast.
"""

from __future__ import annotations

import argparse
import json
import sys
from typing import Tuple


def parse_color(value: str) -> Tuple[int, int, int, float]:
    raw = value.strip()
    if raw.startswith("#"):
        hex_str = raw[1:]
    elif raw.lower().startswith("0x"):
        hex_str = raw[2:]
    else:
        hex_str = raw

    if len(hex_str) == 3:
        r, g, b = (int(c * 2, 16) for c in hex_str)
        return r, g, b, 1.0
    if len(hex_str) == 6:
        r = int(hex_str[0:2], 16)
        g = int(hex_str[2:4], 16)
        b = int(hex_str[4:6], 16)
        return r, g, b, 1.0
    if len(hex_str) == 8:
        a = int(hex_str[0:2], 16) / 255.0
        r = int(hex_str[2:4], 16)
        g = int(hex_str[4:6], 16)
        b = int(hex_str[6:8], 16)
        return r, g, b, a

    raise ValueError(f"Unsupported color format: {value!r}")


def alpha_composite(
    fg: Tuple[int, int, int, float], bg: Tuple[int, int, int, float]
) -> Tuple[float, float, float]:
    fr, fg_c, fb, fa = fg
    br, bg_c, bb, _ = bg
    r = fa * fr + (1.0 - fa) * br
    g = fa * fg_c + (1.0 - fa) * bg_c
    b = fa * fb + (1.0 - fa) * bb
    return r, g, b


def linearize(channel_8bit: float) -> float:
    c = channel_8bit / 255.0
    if c <= 0.04045:
        return c / 12.92
    return ((c + 0.055) / 1.055) ** 2.4


def relative_luminance(rgb: Tuple[float, float, float]) -> float:
    r, g, b = (linearize(c) for c in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast_ratio(l1: float, l2: float) -> float:
    lighter = max(l1, l2)
    darker = min(l1, l2)
    return (lighter + 0.05) / (darker + 0.05)


def to_hex(rgb: Tuple[float, float, float]) -> str:
    r, g, b = (max(0, min(255, round(c))) for c in rgb)
    return f"#{r:02X}{g:02X}{b:02X}"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Compute WCAG 2.2 contrast ratio between foreground and background colors."
    )
    parser.add_argument("foreground", help="Foreground color (#RRGGBB, #AARRGGBB, 0xAARRGGBB, #RGB)")
    parser.add_argument("background", help="Background color (#RRGGBB, #AARRGGBB, 0xAARRGGBB, #RGB)")
    parser.add_argument("--json", action="store_true", help="Output result as JSON")
    args = parser.parse_args()

    try:
        fg = parse_color(args.foreground)
        bg = parse_color(args.background)
    except ValueError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2

    effective_fg = alpha_composite(fg, bg)
    effective_bg = (float(bg[0]), float(bg[1]), float(bg[2]))

    l_fg = relative_luminance(effective_fg)
    l_bg = relative_luminance(effective_bg)
    ratio = contrast_ratio(l_fg, l_bg)

    result = {
        "foreground_input": args.foreground,
        "background_input": args.background,
        "effective_foreground_hex": to_hex(effective_fg),
        "effective_background_hex": to_hex(effective_bg),
        "foreground_alpha": round(fg[3], 4),
        "foreground_luminance": round(l_fg, 6),
        "background_luminance": round(l_bg, 6),
        "contrast_ratio": round(ratio, 2),
        "wcag_2_2": {
            "normal_text_aa_4_5": ratio >= 4.5,
            "large_text_aa_3_0": ratio >= 3.0,
            "non_text_aa_3_0": ratio >= 3.0,
            "normal_text_aaa_7_0": ratio >= 7.0,
            "large_text_aaa_4_5": ratio >= 4.5,
        },
    }

    if args.json:
        print(json.dumps(result, ensure_ascii=False, indent=2))
    else:
        print(f"Foreground : {result['effective_foreground_hex']} (alpha={result['foreground_alpha']}, L={result['foreground_luminance']})")
        print(f"Background : {result['effective_background_hex']} (L={result['background_luminance']})")
        print(f"Ratio      : {result['contrast_ratio']}:1")
        print(f"AA Normal  (>=4.5:1): {'PASS' if result['wcag_2_2']['normal_text_aa_4_5'] else 'FAIL'}")
        print(f"AA Large   (>=3.0:1): {'PASS' if result['wcag_2_2']['large_text_aa_3_0'] else 'FAIL'}")
        print(f"AA NonText (>=3.0:1): {'PASS' if result['wcag_2_2']['non_text_aa_3_0'] else 'FAIL'}")
        print(f"AAA Normal (>=7.0:1): {'PASS' if result['wcag_2_2']['normal_text_aaa_7_0'] else 'FAIL'}")
        print(f"AAA Large  (>=4.5:1): {'PASS' if result['wcag_2_2']['large_text_aaa_4_5'] else 'FAIL'}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
