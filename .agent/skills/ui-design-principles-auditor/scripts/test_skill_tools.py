#!/usr/bin/env python3
"""Unit, Integration, and E2E tests for ui-design-principles-auditor (v2.9.2).

Run standalone Unit + E2E tests (zero external skill dependency):
  python3 test_skill_tools.py --suite unit

Run real external Integration tests (requires color-contrast-auditor):
  python3 test_skill_tools.py --suite integration

Run all tests (Unit + E2E + Integration):
  python3 test_skill_tools.py --suite all
"""

from __future__ import annotations

import argparse
import re
import sys
import unittest
from pathlib import Path
from unittest import mock

SKILL_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SKILL_DIR / "scripts"))

import check_contrast_bridge as bridge  # noqa: E402
from validate_report import validate_report_text  # noqa: E402


class UnitTests(unittest.TestCase):
    """Pure unit tests with zero dependency on external color-contrast-auditor."""

    def test_rgba_vs_argb_8digit_parsing(self) -> None:
        # Web CSS #RRGGBBAA: #FF000080 -> Red=255, Green=0, Blue=0, Alpha~0.502
        r, g, b, a = bridge.parse_color_to_rgba("#FF000080", display_context="web")
        self.assertEqual((r, g, b), (255, 0, 0))
        self.assertAlmostEqual(a, 128 / 255.0, places=3)

        # Flutter 0xAARRGGBB: 0x80FF0000 -> Red=255, Green=0, Blue=0, Alpha~0.502
        r2, g2, b2, a2 = bridge.parse_color_to_rgba("0x80FF0000", display_context="flutter")
        self.assertEqual((r2, g2, b2), (255, 0, 0))
        self.assertAlmostEqual(a2, 128 / 255.0, places=3)

    def test_alpha_stack_compositing_standalone(self) -> None:
        hex_out, err = bridge.composite_alpha_stack(
            [
                {"color": "#FFFFFF", "opacity": 1.0},
                {"color": "#000000", "opacity": 0.5},
            ],
            display_context="flutter",
        )
        self.assertIsNone(err)
        self.assertEqual(hex_out, "#808080")

    def test_alpha_stack_non_opaque_base_returns_dynamic_bg(self) -> None:
        hex_out, err = bridge.composite_alpha_stack(
            [{"color": "#FFFFFF", "opacity": 0.5}],
            display_context="web",
        )
        self.assertIsNone(hex_out)
        self.assertEqual(err, "E_DYNAMIC_BG")

    def test_large_text_classification_from_typography(self) -> None:
        # 18pt normal -> large text (24 CSS px)
        self.assertTrue(
            bridge.is_wcag_large_text(
                {"element_role": "normal_text", "typography": {"font_size": 18, "unit": "pt", "is_bold": False}}
            )
        )
        # 14pt bold -> large text (18.67 CSS px)
        self.assertTrue(
            bridge.is_wcag_large_text(
                {"element_role": "normal_text", "typography": {"font_size": 14, "unit": "pt", "is_bold": True}}
            )
        )
        # 18sp / 18dp normal -> NOT large text (18 CSS px < 24 CSS px)
        self.assertFalse(
            bridge.is_wcag_large_text(
                {"element_role": "normal_text", "typography": {"font_size": 18, "unit": "sp", "is_bold": False}}
            )
        )
        self.assertFalse(
            bridge.is_wcag_large_text(
                {"element_role": "normal_text", "typography": {"font_size": 18, "unit": "dp", "is_bold": False}}
            )
        )
        # 14dp bold -> NOT large text (14 CSS px < 18.67 CSS px)
        self.assertFalse(
            bridge.is_wcag_large_text(
                {"element_role": "normal_text", "typography": {"font_size": 14, "unit": "dp", "is_bold": True}}
            )
        )
        # 24dp normal & 19sp bold -> large text
        self.assertTrue(
            bridge.is_wcag_large_text(
                {"element_role": "normal_text", "typography": {"font_size": 24, "unit": "dp", "is_bold": False}}
            )
        )
        self.assertTrue(
            bridge.is_wcag_large_text(
                {"element_role": "normal_text", "typography": {"font_size": 19, "unit": "sp", "is_bold": True}}
            )
        )
        # Android text scaling and density are presentation settings, not base WCAG size.
        self.assertFalse(
            bridge.is_wcag_large_text(
                {"element_role": "normal_text", "typography": {"font_size": 14, "unit": "sp", "is_bold": False, "text_scale_factor": 2.0}}
            )
        )
        self.assertFalse(
            bridge.is_wcag_large_text(
                {"element_role": "normal_text", "typography": {"font_size": 18, "unit": "dp", "is_bold": False, "density_scale": 2.0}}
            )
        )

    def test_gradient_interpolation_finds_worst_color_independently(self) -> None:
        # Even if interpolated_worst_color is omitted or optimistic (#000000), sampling stops finds #FFFFFF as worst for white text
        worst, err = bridge._resolve_gradient_worst_color(
            {
                "gradient_type": "linear",
                "stops": [{"offset": 0.0, "color": "#000000"}, {"offset": 1.0, "color": "#FFFFFF"}],
                "interpolated_worst_color": "#000000",
            },
            fg_hex="#FFFFFF",
            display_context="web",
        )
        self.assertIsNone(err)
        self.assertEqual(worst, "#FFFFFF")

    def test_solid_non_opaque_background_rejected(self) -> None:
        bg, err = bridge._resolve_background(
            {"type": "solid", "solid_color": "#FFFFFF80", "sampling_method": "exact_code"},
            fg_hex="#000000",
            display_context="web",
        )
        self.assertIsNone(bg)
        self.assertEqual(err, "E_DYNAMIC_BG")

    def test_business_rules_reject_contradictory_response(self) -> None:
        req = {"element_role": "normal_text"}
        contradictory = {
            "status": "pass",
            "contrast_ratio": 1.0,
            "success_criteria": {
                "SC_1_4_3_contrast_minimum": "fail",
                "SC_1_4_11_non_text_contrast": "not_applicable",
            },
            "suggested_alternative": None,
            "evidence_type": "E4",
            "tool_version": "color-contrast-auditor/1.0.0",
            "error_code": None,
        }
        errs = bridge.validate_response_business_rules(req, contradictory)
        self.assertTrue(len(errs) > 0)

    def test_business_rules_reject_ratio_status_mismatch(self) -> None:
        normal_req = {
            "element_role": "normal_text",
            "typography": {"font_size": 16, "unit": "px", "is_bold": False},
        }
        normal_pass = {
            "status": "pass",
            "contrast_ratio": 1.0,
            "success_criteria": {
                "SC_1_4_3_contrast_minimum": "pass",
                "SC_1_4_11_non_text_contrast": "not_applicable",
            },
            "error_code": None,
        }
        errs = bridge.validate_response_business_rules(normal_req, normal_pass)
        self.assertTrue(any("contradicts contrast_ratio" in err for err in errs))

        large_req = {
            "element_role": "normal_text",
            "typography": {"font_size": 24, "unit": "px", "is_bold": False},
        }
        large_fail = {
            "status": "fail",
            "contrast_ratio": 3.5,
            "success_criteria": {
                "SC_1_4_3_contrast_minimum": "fail",
                "SC_1_4_11_non_text_contrast": "not_applicable",
            },
            "error_code": None,
        }
        errs = bridge.validate_response_business_rules(large_req, large_fail)
        self.assertTrue(any("contradicts contrast_ratio" in err for err in errs))

    def test_gradient_bounding_box_limits_sampling(self) -> None:
        worst, err = bridge._resolve_gradient_worst_color(
            {
                "gradient_type": "linear",
                "stops": [
                    {"offset": 0.0, "color": "#FFFFFF"},
                    {"offset": 1.0, "color": "#000000"},
                ],
                "text_bounding_box": {"offset_start": 0.0, "offset_end": 0.25},
            },
            fg_hex="#FFFFFF",
            display_context="web",
        )
        self.assertIsNone(err)
        self.assertEqual(worst, "#FFFFFF")

    def test_gradient_bounding_box_maps_across_real_stop_offsets(self) -> None:
        worst, err = bridge._resolve_gradient_worst_color(
            {
                "gradient_type": "linear",
                "stops": [
                    {"offset": 0.0, "color": "#FFFFFF"},
                    {"offset": 0.5, "color": "#808080"},
                    {"offset": 1.0, "color": "#000000"},
                ],
                "text_bounding_box": {"offset_start": 0.5, "offset_end": 0.75},
            },
            fg_hex="#FFFFFF",
            display_context="web",
        )
        self.assertIsNone(err)
        # The text region is on the gray-to-black segment, never on the
        # independent first white-to-gray segment.
        self.assertNotEqual(worst, "#FFFFFF")

    def test_gradient_ignores_interpolated_worst_color_outside_bounding_box(self) -> None:
        # Text sits on [0.0, 0.25] (#000000 -> #404040). A caller-provided
        # interpolated_worst_color (#FFFFFF) from the far end [0.25..1.0]
        # must be rejected so it cannot trigger a false positive.
        worst, err = bridge._resolve_gradient_worst_color(
            {
                "gradient_type": "linear",
                "stops": [
                    {"offset": 0.0, "color": "#000000"},
                    {"offset": 1.0, "color": "#FFFFFF"},
                ],
                "text_bounding_box": {"offset_start": 0.0, "offset_end": 0.25},
                "interpolated_worst_color": "#FFFFFF",
            },
            fg_hex="#FFFFFF",
            display_context="web",
        )
        self.assertIsNone(err)
        self.assertEqual(worst, "#404040")

    def test_radial_and_sweep_gradients_return_unbounded(self) -> None:
        for gtype in ("radial", "sweep"):
            worst, err = bridge._resolve_gradient_worst_color(
                {
                    "gradient_type": gtype,
                    "stops": [
                        {"offset": 0.0, "color": "#000000"},
                        {"offset": 1.0, "color": "#FFFFFF"},
                    ],
                },
                fg_hex="#FFFFFF",
                display_context="flutter",
            )
            self.assertIsNone(worst)
            self.assertEqual(err, "E_GRADIENT_UNBOUNDED")

    def test_contradictory_large_text_role_and_small_font_rejected(self) -> None:
        contradictory_req = {
            "target_id": "UID-CTR-CONTRADICT",
            "foreground": "#595959",
            "background": {"type": "solid", "solid_color": "#FFFFFF", "sampling_method": "exact_code"},
            "element_role": "large_text",
            "typography": {"font_size": 12, "unit": "sp", "display_context": "android", "is_bold": False},
        }
        self.assertFalse(bridge.is_wcag_large_text(contradictory_req))
        res, errs = bridge.evaluate_payload({"request": contradictory_req})
        self.assertEqual(res["response"]["status"], "error")
        self.assertEqual(res["response"]["error_code"], "E_INVALID_REQUEST")
        self.assertTrue(any("contradicts measurable typography" in err for err in errs))

        # Business rules must also reject a passing 3.2:1 response for that contradictory request.
        fake_pass = {
            "status": "pass",
            "contrast_ratio": 3.2,
            "success_criteria": {
                "SC_1_4_3_contrast_minimum": "pass",
                "SC_1_4_11_non_text_contrast": "not_applicable",
            },
            "error_code": None,
        }
        br_errs = bridge.validate_response_business_rules(contradictory_req, fake_pass)
        self.assertTrue(any("contradicts measurable typography" in err for err in br_errs))

    def test_evaluate_payload_mocked_standalone(self) -> None:
        payload = {
            "request": {
                "target_id": "UID-CTR-MOCK-E2E",
                "foreground": "#1A1C1E",
                "background": {"type": "solid", "solid_color": "#FFFFFF", "sampling_method": "exact_code"},
                "element_role": "normal_text",
                "typography": {"font_size": 14, "unit": "sp", "display_context": "flutter", "is_bold": False},
            }
        }
        fake_proc = mock.Mock(returncode=0, stdout='{"contrast_ratio": 16.95}', stderr="")
        with (
            mock.patch.object(bridge, "_get_contrast_tool_version", return_value=("1.0.0", None)),
            mock.patch.object(bridge.subprocess, "run", return_value=fake_proc),
        ):
            res, errs = bridge.evaluate_payload(payload)
        self.assertEqual(errs, [])
        self.assertEqual(res["response"]["status"], "pass")
        self.assertEqual(res["response"]["contrast_ratio"], 16.95)
        self.assertEqual(res["response"]["tool_version"], "color-contrast-auditor/1.0.0")

    def test_schema_rejects_invalid_role_and_unwrapped_request(self) -> None:
        bad_role = {
            "request": {
                "target_id": "UID-CTR-BAD",
                "foreground": "#1A1C1E",
                "background": {"type": "solid", "solid_color": "#FFFFFF", "sampling_method": "exact_code"},
                "element_role": "totally_invalid_role",
                "typography": {"display_context": "web"},
            }
        }
        res, errs = bridge.evaluate_payload(bad_role)
        self.assertTrue(len(errs) > 0)
        self.assertEqual(res["response"]["error_code"], "E_INVALID_REQUEST")

        unwrapped = bad_role["request"]
        res2, errs2 = bridge.evaluate_payload(unwrapped)
        self.assertTrue(len(errs2) > 0)
        self.assertEqual(res2["response"]["error_code"], "E_INVALID_REQUEST")


class IntegrationTests(unittest.TestCase):
    """Integration tests against real color-contrast-auditor + error simulations."""

    def test_solid_gradient_and_image_end_to_end(self) -> None:
        cases = [
            {
                "request": {
                    "target_id": "UID-CTR-SOLID",
                    "foreground": "#1A1C1E",
                    "background": {"type": "solid", "solid_color": "#FFFFFF", "sampling_method": "exact_code"},
                    "element_role": "normal_text",
                    "typography": {"font_size": 14, "unit": "sp", "display_context": "flutter", "is_bold": False},
                }
            },
            {
                "request": {
                    "target_id": "UID-CTR-GRADIENT",
                    "foreground": "#FFFFFF",
                    "background": {
                        "type": "gradient",
                        "gradient_spec": {
                            "gradient_type": "linear",
                            "stops": [{"offset": 0.0, "color": "#1E88E5"}, {"offset": 1.0, "color": "#64B5F6"}],
                            "interpolated_worst_color": "#64B5F6",
                        },
                        "sampling_method": "worst_region_composite",
                    },
                    "element_role": "normal_text",
                    "typography": {"font_size": 16, "unit": "px", "display_context": "web", "is_bold": False},
                }
            },
            {
                "request": {
                    "target_id": "UID-CTR-IMAGE",
                    "foreground": "#FFFFFF",
                    "background": {
                        "type": "image",
                        "image_region": {"source_ref": "hero_banner.png", "sampled_worst_color": "#B0BEC5"},
                        "sampling_method": "pixel_sample",
                    },
                    "element_role": "large_text",
                    "typography": {"font_size": 24, "unit": "px", "display_context": "web", "is_bold": False},
                }
            },
        ]
        for payload in cases:
            res, errs = bridge.evaluate_payload(payload)
            self.assertEqual(errs, [], f"Errors for {payload['request']['target_id']}: {errs}")
            self.assertEqual(res["response"]["evidence_type"], "E4")
            self.assertTrue(res["response"]["tool_version"].startswith("color-contrast-auditor/1."))

    def test_malformed_external_output_returns_e_unavailable(self) -> None:
        payload = {
            "request": {
                "target_id": "UID-CTR-MALFORMED",
                "foreground": "#1A1C1E",
                "background": {"type": "solid", "solid_color": "#FFFFFF", "sampling_method": "exact_code"},
                "element_role": "normal_text",
                "typography": {"display_context": "flutter"},
            }
        }
        fake_proc = mock.Mock(returncode=0, stdout="{not-valid-json", stderr="")
        with (
            mock.patch.object(bridge, "_get_contrast_tool_version", return_value=("1.0.0", None)),
            mock.patch.object(bridge.subprocess, "run", return_value=fake_proc),
        ):
            res, errs = bridge.evaluate_payload(payload)
        self.assertEqual(res["response"]["status"], "error")
        self.assertEqual(res["response"]["error_code"], "E_UNAVAILABLE")
        self.assertTrue(any("Malformed" in e for e in errs))

    def test_version_mismatch_returns_e_version_mismatch(self) -> None:
        payload = {
            "request": {
                "target_id": "UID-CTR-VER",
                "foreground": "#1A1C1E",
                "background": {"type": "solid", "solid_color": "#FFFFFF", "sampling_method": "exact_code"},
                "element_role": "normal_text",
                "typography": {"display_context": "flutter"},
            }
        }
        with mock.patch.object(bridge, "_get_contrast_tool_version", return_value=("2.0.0", "E_VERSION_MISMATCH")):
            res, errs = bridge.evaluate_payload(payload)
        self.assertEqual(res["response"]["status"], "error")
        self.assertEqual(res["response"]["error_code"], "E_VERSION_MISMATCH")
        self.assertTrue(any("E_VERSION_MISMATCH" in e for e in errs))


class ReportValidatorE2ETests(unittest.TestCase):
    """End-to-end structural and semantic validation tests for reports."""

    @classmethod
    def setUpClass(cls) -> None:
        text = (SKILL_DIR / "references" / "report-examples.md").read_text(encoding="utf-8")
        cls.examples = text.split("## النموذج ")[1:]

    def test_golden_reports_pass(self) -> None:
        self.assertEqual(len(self.examples), 3)
        for idx, report in enumerate(self.examples, start=1):
            ok, errs = validate_report_text(report)
            self.assertTrue(ok, f"Golden report {idx} failed: {errs}")

    def test_rejects_audit_mode_missing_from_audit_scope(self) -> None:
        modified = self.examples[0].replace("- **Audit Mode:** `Quick Audit`\n", "")
        ok, errs = validate_report_text(modified)
        self.assertFalse(ok)
        self.assertTrue(any("Audit Scope" in e for e in errs))

    def test_rejects_empty_evidence_field(self) -> None:
        modified = self.examples[1].replace("`Source`: Static Code,", "`Source`: -,")
        ok, errs = validate_report_text(modified)
        self.assertFalse(ok)
        self.assertTrue(any("Source" in e for e in errs))

    def test_rejects_e1_only_confirmed_on_runtime_criterion(self) -> None:
        modified = self.examples[1].replace("E3 — Confirmed", "E1 — Confirmed")
        ok, errs = validate_report_text(modified)
        self.assertFalse(ok)
        self.assertTrue(any("Invalid confidence" in e for e in errs))

    def test_rejects_overall_summary_count_mismatch(self) -> None:
        modified = self.examples[1].replace("`High`: `1`", "`High`: `9`")
        ok, errs = validate_report_text(modified)
        self.assertFalse(ok)
        self.assertTrue(any("Overall Findings mismatch" in e for e in errs))

    def test_rejects_phantom_uid_in_remediation_plan(self) -> None:
        modified = self.examples[1].replace("`UID-002`", "`UID-999`", 1)
        ok, errs = validate_report_text(modified)
        self.assertFalse(ok)
        self.assertTrue(any("does not exist in Findings" in e for e in errs))

    def test_rejects_high_p2_and_needs_verification_mismatch(self) -> None:
        bad_prio = self.examples[1].replace("High / P0", "High / P2")
        ok, errs = validate_report_text(bad_prio)
        self.assertFalse(ok)
        self.assertTrue(any("High' cannot have priority 'P2'" in e for e in errs))

        bad_nv = self.examples[0].replace("`Needs Verification`: `0`", "`Needs Verification`: `99`")
        ok2, errs2 = validate_report_text(bad_nv)
        self.assertFalse(ok2)
        self.assertTrue(any("Needs Verification" in e for e in errs2))

    def test_rejects_comprehensive_audit_without_coverage_list(self) -> None:
        no_cov = self.examples[1].replace("- **Files Covered:** `lib/features/orders/order_create_page.dart`, `lib/core/theme/tokens.dart`\n", "")
        ok, errs = validate_report_text(no_cov)
        self.assertFalse(ok)
        self.assertTrue(any("Files Covered" in e for e in errs))

    def test_rejects_missing_summary_statistics_and_placeholder_location(self) -> None:
        modified = self.examples[1]
        modified = re.sub(r"`?(Critical|High|Medium|Low|Confirmed|Likely|Needs Verification)`?\s*[:：]\s*`?\d+`?", "", modified)
        ok, errs = validate_report_text(modified)
        self.assertFalse(ok)
        self.assertTrue(any("missing required" in err for err in errs))

        placeholder = self.examples[1].replace(
            "- **الموقع الدقيق:** `lib/features/orders/order_create_page.dart`، `OrderSummaryCard`، السطر `84`.",
            "- **الموقع الدقيق:** TBD PLACEHOLDER.",
        )
        ok2, errs2 = validate_report_text(placeholder)
        self.assertFalse(ok2)
        self.assertTrue(any("الموقع الدقيق" in err for err in errs2))

    def test_rejects_placeholder_coverage_and_medium_p0(self) -> None:
        bad_coverage = self.examples[1].replace(
            "- **Files Covered:** `lib/features/orders/order_create_page.dart`, `lib/core/theme/tokens.dart`",
            "- **Files Covered:** —",
        )
        ok, errs = validate_report_text(bad_coverage)
        self.assertFalse(ok)
        self.assertTrue(any("real coverage" in err for err in errs))

        bad_priority = self.examples[1].replace("Medium / P1", "Medium / P0")
        ok, errs = validate_report_text(bad_priority)
        self.assertFalse(ok)
        self.assertTrue(any("Medium' cannot have priority 'P0'" in err for err in errs))

    def test_remediation_plan_must_include_p0_p1_findings(self) -> None:
        bad_plan = self.examples[1].replace(
            "1. **`P0`:** إصلاح حجب التركيز في `UID-001`.",
            "1. **`P0`:** إصلاح اكتشاف آخر.",
        )
        ok, errs = validate_report_text(bad_plan)
        self.assertFalse(ok)
        self.assertTrue(any("UID-001" in err and "P0/P1" in err for err in errs))


def main() -> int:
    parser = argparse.ArgumentParser(description="Run ui-design-principles-auditor test suites.")
    parser.add_argument("--suite", choices=["unit", "integration", "all"], default="all")
    args = parser.parse_args()

    loader = unittest.TestLoader()
    suite = unittest.TestSuite()
    if args.suite in ("unit", "all"):
        suite.addTests(loader.loadTestsFromTestCase(UnitTests))
        suite.addTests(loader.loadTestsFromTestCase(ReportValidatorE2ETests))
    if args.suite in ("integration", "all"):
        suite.addTests(loader.loadTestsFromTestCase(IntegrationTests))

    runner = unittest.TextTestRunner(verbosity=2)
    result = runner.run(suite)
    return 0 if result.wasSuccessful() else 1


if __name__ == "__main__":
    raise SystemExit(main())
