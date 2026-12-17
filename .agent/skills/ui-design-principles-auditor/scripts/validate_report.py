#!/usr/bin/env python3
"""Validate UI Design Principles Auditor reports against v2.9.0 quality rules."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

REQUIRED_SECTIONS = [
    "Executive Summary",
    "Audit Scope",
    "Screen Context & User Goals",
    "Design System Inventory",
    "Methodology & Evidence Types",
    "Overall Findings",
    "Findings by Layer & Design Principle",
    "Cross-Screen Consistency Analysis",
    "Visual Accessibility Observations",
    "Prioritized Remediation Plan",
    "Verification Requirements",
    "Limitations & Unverified Areas",
]

REQUIRED_EVIDENCE_FIELDS = [
    "Source",
    "Tool & Version",
    "Test Environment",
    "Tested Scope",
    "Result",
    "Limitations",
]


def _extract_section(text: str, section_name: str) -> Optional[str]:
    pattern = (
        rf"^#{{1,4}}\s*(?:\d+\.\s*)?{re.escape(section_name)}\b(.*?)"
        rf"(?=^#{{1,4}}\s|\Z)"
    )
    match = re.search(pattern, text, re.MULTILINE | re.DOTALL)
    return match.group(1) if match else None


def _extract_evidence_value(block: str, field_name: str) -> Optional[str]:
    pattern = (
        rf"(?:`|\*\*|-\s*)?{re.escape(field_name)}(?:`|\*\*)?\s*[:：]\s*"
        rf"(?:`([^`\n]*)`|([^\n,)]+))"
    )
    match = re.search(pattern, block)
    if not match:
        return None
    raw_val = match.group(1) if match.group(1) is not None else match.group(2)
    val = raw_val.strip().strip("*").strip()
    if val in ("", "-", "—", "N/A", "null", "None"):
        return None
    return val


def _extract_summary_count(summary_body: str, label: str) -> Optional[int]:
    match = re.search(rf"`?{re.escape(label)}`?\s*[:：]\s*`?(\d+)`?", summary_body)
    return int(match.group(1)) if match else None


def validate_report_text(text: str) -> Tuple[bool, List[str]]:
    errors: List[str] = []

    # 1. Check all 12 mandatory sections
    for section in REQUIRED_SECTIONS:
        if _extract_section(text, section) is None:
            errors.append(f"Missing mandatory section: '{section}'")

    # 2. Check Audit Mode strictly inside 'Audit Scope' section
    audit_scope_body = _extract_section(text, "Audit Scope")
    if audit_scope_body is not None:
        mode_match = re.search(r"\b(Quick Audit|Comprehensive Audit)\b", audit_scope_body)
        if not mode_match:
            errors.append(
                "Missing Audit Mode ('Quick Audit' or 'Comprehensive Audit') inside 'Audit Scope' section."
            )
        elif mode_match.group(1) == "Comprehensive Audit":
            if not re.search(
                r"(Files Covered|Covered Screens|Covered Components|الشاشات المغطاة)",
                audit_scope_body,
            ):
                errors.append(
                    "Comprehensive Audit must explicitly list 'Files Covered' / 'Covered Screens' in 'Audit Scope'."
                )

    # 3. Check Limitations & Unverified Areas is non-empty
    lim_body = _extract_section(text, "Limitations & Unverified Areas")
    if lim_body is not None and len(lim_body.strip()) < 10:
        errors.append("Section 'Limitations & Unverified Areas' must not be empty.")

    # 4. Validate each Finding block (UID-xxx) + semantic consistency
    finding_blocks = re.split(r"(?=-\s+\*\*المعرّف:\*\*\s*`?UID-\d+`?)", text)
    seen_uids: List[str] = []
    severity_counts: Dict[str, int] = {"Critical": 0, "High": 0, "Medium": 0, "Low": 0}
    confidence_counts: Dict[str, int] = {"Confirmed": 0, "Likely": 0, "Needs Verification": 0}

    for block in finding_blocks[1:]:
        id_match = re.search(r"`?(UID-\d+)`?", block)
        uid = id_match.group(1) if id_match else "UID-UNKNOWN"
        if uid in seen_uids:
            errors.append(f"[{uid}] Duplicate finding ID detected.")
        seen_uids.append(uid)

        for field in REQUIRED_EVIDENCE_FIELDS:
            if _extract_evidence_value(block, field) is None:
                errors.append(f"[{uid}] Missing or empty required evidence field: '{field}'")

        # Exact location check
        loc_match = re.search(r"\*\*الموقع الدقيق[^:：]*[:：]\*\*\s*(.+)", block)
        if not loc_match or len(loc_match.group(1).strip()) < 4:
            errors.append(f"[{uid}] Missing or empty 'الموقع الدقيق' field.")

        # Severity & Priority consistency per Priority Decision Table
        sev_prio = re.search(r"\*\*الشدة والأولوية:\*\*\s*`?(Critical|High|Medium|Low)\s*/\s*(P[012])`?", block)
        if sev_prio:
            sev, prio = sev_prio.group(1), sev_prio.group(2)
            severity_counts[sev] += 1
            if sev == "Critical" and prio != "P0":
                errors.append(f"[{uid}] Severity 'Critical' must have priority 'P0', got '{prio}'.")
            if sev == "High" and prio == "P2":
                errors.append(f"[{uid}] Severity 'High' cannot have priority 'P2' (must be 'P0' or 'P1').")
            if sev == "Low" and prio != "P2":
                errors.append(f"[{uid}] Severity 'Low' must have priority 'P2', got '{prio}'.")

        # Confidence count
        conf_match = re.search(
            r"\*\*نوع الدليل ومستوى الثقة:\*\*\s*`?[^`\n]*?(Confirmed|Likely|Needs Verification)",
            block,
        )
        if conf_match:
            confidence_counts[conf_match.group(1)] += 1

        # Prevent E1-only Confirmed claims for runtime/contrast-only criteria
        is_e1_only_confirmed = bool(
            re.search(r"E1\s*[—-]\s*Confirmed", block)
            and not re.search(r"E[234]", block)
        )
        requires_runtime_or_tool = bool(
            re.search(r"\b(Overflow|2\.4\.11|1\.4\.3|1\.4\.11|1\.4\.10)\b", block, re.IGNORECASE)
        )
        if is_e1_only_confirmed and requires_runtime_or_tool:
            errors.append(
                f"[{uid}] Invalid confidence: cannot mark runtime/contrast issue as 'E1 — Confirmed' without E3/E4."
            )

    # 5. Semantic check: Overall Findings counts vs actual Findings
    overall_body = _extract_section(text, "Overall Findings")
    if overall_body is not None:
        for sev_key, actual_sev in severity_counts.items():
            reported_sev = _extract_summary_count(overall_body, sev_key)
            if reported_sev is not None and reported_sev != actual_sev:
                errors.append(
                    f"Overall Findings mismatch for '{sev_key}': reported {reported_sev}, actual findings {actual_sev}."
                )
        for conf_key in ("Confirmed", "Likely", "Needs Verification"):
            reported_conf = _extract_summary_count(overall_body, conf_key)
            if reported_conf is not None and reported_conf != confidence_counts[conf_key]:
                errors.append(
                    f"Overall Findings mismatch for '{conf_key}': reported {reported_conf}, actual findings {confidence_counts[conf_key]}."
                )

    # 6. Semantic check: Prioritized Remediation Plan UIDs must exist in Findings
    remediation_body = _extract_section(text, "Prioritized Remediation Plan")
    if remediation_body is not None:
        referenced_uids = set(re.findall(r"\b(UID-\d+)\b", remediation_body))
        for ref_uid in sorted(referenced_uids):
            if ref_uid not in seen_uids:
                errors.append(
                    f"Prioritized Remediation Plan references '{ref_uid}' which does not exist in Findings."
                )

    return len(errors) == 0, errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate a UI Design Principles Auditor report.")
    parser.add_argument("report_path", type=Path, help="Path to markdown report file")
    args = parser.parse_args()

    if not args.report_path.exists():
        print(f"Error: File not found: {args.report_path}", file=sys.stderr)
        return 2

    text = args.report_path.read_text(encoding="utf-8")
    ok, errors = validate_report_text(text)
    if ok:
        print(f"PASS: {args.report_path} satisfies all v2.9.0 report quality rules.")
        return 0

    print(f"FAIL: {args.report_path} has {len(errors)} validation error(s):", file=sys.stderr)
    for err in errors:
        print(f"  - {err}", file=sys.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
