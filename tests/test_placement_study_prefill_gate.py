import importlib.util
from pathlib import Path
import unittest


MODULE_PATH = Path(__file__).resolve().parents[1] / "tools" / "placement_study_prefill_gate.py"
SPEC = importlib.util.spec_from_file_location("placement_study_prefill_gate", MODULE_PATH)
GATE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(GATE)


class PlacementStudyPrefillGateTests(unittest.TestCase):
    def test_clean_numeric_p2048_is_matched_and_positive(self):
        result = GATE.parse_log(
            "[strata] engine started: strata --prefill 2048 --max-context 262144\n"
            "strata serve: session is up"
        )
        self.assertEqual(result["status"], "matched")
        self.assertEqual(result["effective_prefill"], 2048)
        self.assertEqual(result["effective_source"], "numeric-argv-without-fallback")

    def test_startup_buffer_line_marks_1536_1024_and_512_unmatched(self):
        for chunk in (1536, 1024, 512):
            with self.subTest(chunk=chunk):
                result = GATE.parse_log(
                    "[strata] engine started: strata --prefill 2048\n"
                    f"strata serve: a 2048-token chunk's prompt buffers need 852 MiB on CUDA0, "
                    f"1348 MiB free: {chunk}-token chunks"
                )
                self.assertEqual(result["status"], "unmatched")
                self.assertEqual(result["effective_prefill"], chunk)
                self.assertEqual(result["effective_source"], "startup-downgrade")
                self.assertTrue(any(d["kind"] == "startup-prefill-chunk" for d in result["diagnostics"]))

    def test_later_control_log_device_buffer_failure_is_unmatched_and_retained(self):
        result = GATE.parse_logs({
            "engine.log": "[strata] engine started: strata --prefill 2048\nstrata serve: session is up",
            "control.stderr.log": "strata generate: device buffers for a chunk of 2048 tokens do not fit",
        })
        self.assertEqual(result["status"], "unmatched")
        self.assertEqual(result["effective_prefill"], 2048)
        self.assertTrue(any(d["kind"] == "late-fallback" and d["source"] == "control.stderr.log"
                            and "device buffers" in d["text"] for d in result["diagnostics"]))

    def test_expected_p2048_cannot_be_overridden_by_smaller_argv(self):
        result = GATE.parse_log("[strata] engine started: strata --prefill 1536")
        self.assertEqual(result["status"], "unmatched")
        self.assertEqual(result["configured_prefill"], 1536)
        self.assertEqual(result["effective_prefill"], 1536)
        self.assertTrue(any(d["kind"] == "configured-prefill-mismatch" for d in result["diagnostics"]))

    def test_missing_effective_prefill_is_unmatched(self):
        result = GATE.parse_log("strata generate: session is up")
        self.assertEqual(result["status"], "unmatched")
        self.assertEqual(result["effective_prefill"], 0)
        self.assertTrue(any(d["kind"] == "missing-positive-effective-prefill" for d in result["diagnostics"]))

    def test_startup_and_later_diagnostics_are_both_kept(self):
        result = GATE.parse_log(
            "[strata] engine started: strata --prefill 2048\n"
            "strata serve: a 2048-token chunk's prompt buffers need 852 MiB on CUDA0, 1348 MiB free: 1024-token chunks\n"
            "strata generate: device buffers for a chunk of 1024 tokens do not fit"
        )
        self.assertEqual(result["status"], "unmatched")
        kinds = [d["kind"] for d in result["diagnostics"]]
        self.assertIn("startup-prefill-chunk", kinds)
        self.assertIn("late-fallback", kinds)


if __name__ == "__main__":
    unittest.main()
