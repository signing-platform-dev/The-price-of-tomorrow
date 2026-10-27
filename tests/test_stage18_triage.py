"""Stage 18: synthetic fixtures check the tooling, never fake human playtests."""
import json
import pathlib
import subprocess
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "release"))
import stage18_triage as triage


def fixture():
    return {
        "schema": 1, "source": "stage18_offline_volunteer_form",
        "attestation": {"ran_on_physical_pc": True, "human_review": True},
        "source_commit": "a" * 40,
        "device": {"platform": "windows", "os": "Windows test fixture",
                   "hardware_optional": "", "profile": "Low",
                   "input": "keyboard_mouse", "minutes": 35},
        "fps": {"p10": 28.5, "median": 43.0},
        "ratings": {key: None for key in triage.RATINGS},
        "completed_tasks": ["new_life", "navigate", "buy_sell"],
        "issues": [{"severity": "blocking", "area": "saving",
                    "steps": "Synthetic reproduction text",
                    "observed": "Synthetic observed string",
                    "expected": "Synthetic expected string"}],
    }


class EvidenceValidation(unittest.TestCase):
    def test_valid_fixture_is_self_report_only_and_sanitized(self):
        result = triage.summarize([("opaque-1", triage.validate(fixture()))])
        self.assertEqual(result["platform_counts"], {"windows": 1})
        self.assertEqual(result["blocking_or_high_open"], 1)
        self.assertEqual(result["commercial_release_signoff"],
                         "PENDING HUMAN REVIEW — never automatic")
        raw = json.dumps(result)
        self.assertNotIn("Synthetic reproduction text", raw)
        self.assertNotIn("Windows test fixture", raw)
        self.assertNotIn("a" * 40, raw)

    def test_invalid_human_claim_rejected(self):
        report = fixture()
        report["attestation"]["ran_on_physical_pc"] = False
        with self.assertRaises(triage.InvalidReport):
            triage.validate(report)

    def test_invalid_scores_and_fps_rejected(self):
        report = fixture()
        report["ratings"]["comfort"] = 8
        with self.assertRaises(triage.InvalidReport):
            triage.validate(report)
        report = fixture()
        report["fps"]["p10"] = 51
        with self.assertRaises(triage.InvalidReport):
            triage.validate(report)

    def test_sensitive_text_and_long_issues_rejected(self):
        report = fixture()
        report["issues"][0]["steps"] = "Send details to test@example.com"
        with self.assertRaises(triage.InvalidReport):
            triage.validate(report)
        report = fixture()
        report["issues"][0]["steps"] = "x" * 501
        with self.assertRaises(triage.InvalidReport):
            triage.validate(report)

    def test_five_distinct_scores_are_not_required(self):
        report = fixture()
        report["ratings"]["continue_playing"] = 2
        summary = triage.summarize([("opaque-1", triage.validate(report))])
        self.assertEqual(summary["rating_summaries"]["continue_playing"],
                         {"responses": 1, "mean": 2.0})
        self.assertEqual(summary["rating_summaries"]["comfort"],
                         {"responses": 0, "mean": None})

    def test_cli_deduplicates_exact_reports_and_fails_bad_input(self):
        with tempfile.TemporaryDirectory() as folder:
            a = pathlib.Path(folder) / "one.json"
            b = pathlib.Path(folder) / "two.json"
            a.write_text(json.dumps(fixture()), encoding="utf-8")
            b.write_text(a.read_text(encoding="utf-8"), encoding="utf-8")
            result = subprocess.run([sys.executable, str(ROOT / "release/stage18_triage.py"),
                                     str(a), str(b)], text=True, capture_output=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(json.loads(result.stdout)["report_count"], 1)
            b.write_text('{"schema":1, "source":"wrong"}', encoding="utf-8")
            result = subprocess.run([sys.executable, str(ROOT / "release/stage18_triage.py"),
                                     str(a), str(b)], text=True, capture_output=True)
            self.assertEqual(result.returncode, 2)
            self.assertIn("INVALID PLAYTEST INPUT", result.stderr)

    def test_offline_form_contract(self):
        html = (ROOT / "release/STAGE18_OFFLINE_FEEDBACK.html").read_text(encoding="utf-8")
        for marker in ('source:"stage18_offline_volunteer_form"',
                       "human_review:true", "ran_on_physical_pc:true",
                       "URL.createObjectURL", "completed_tasks", 'id="report"'):
            self.assertIn(marker, html)
        self.assertNotIn("<script src=", html)
        self.assertNotIn("<link rel=", html)


if __name__ == "__main__":
    unittest.main()
