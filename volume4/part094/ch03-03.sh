# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 3: Confirming That the Report Is in the HTTP Response
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_security_analysis_api.py")
source = path.read_text()

old_import = (
    "from app.schemas.security_event import SecurityEvent\n"
)
new_import = (
    "from app.schemas.security_event import SecurityEvent\n"
    "from app.schemas.security_report import SecurityReport\n"
)

if new_import not in source:
    if old_import not in source:
        raise SystemExit("IMPORT_ANCHOR_NOT_FOUND")
    source = source.replace(old_import, new_import, 1)

old_return = """        policy_decision=SimpleNamespace(
            allowed=True,
            reason="Policy permits notification",
            action_proposal=action,
        ),
    )
"""

new_return = """        policy_decision=SimpleNamespace(
            allowed=True,
            reason="Policy permits notification",
            action_proposal=action,
        ),
        report=SecurityReport(
            requested_language="ja",
            summary="HTTP integration security report",
            reasoning="Synthetic test evidence",
            severity="high",
            confidence=0.95,
            recommended_action="notify",
            event_count=1,
            evidence_event_ids=(event_id,),
            correlated_event_ids=(),
            uncorrelated_event_ids=(event_id,),
            incident_count=0,
            policy_allowed=True,
            policy_reason="Policy permits notification",
            policy_action_type="notify",
            requires_human_approval=True,
            limitations=("Synthetic test report",),
        ),
    )
"""

if new_return not in source:
    if old_return not in source:
        raise SystemExit("RESULT_ANCHOR_NOT_FOUND")
    source = source.replace(old_return, new_return, 1)

old_analysis_assert = """        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
"""
new_analysis_assert = """        self.assertIn("policy_decision", body)
        self.assertIn("report", body)
        self.assertEqual(
            body["report"]["summary"],
            "HTTP integration security report",
        )
        self.assertEqual(body["report"]["requested_language"], "ja")
        self.assertEqual(body["report"]["event_count"], 1)
        self.assertTrue(body["report"]["policy_allowed"])
        self.assertTrue(body["policy_decision"]["allowed"])
"""

if old_analysis_assert not in source:
    raise SystemExit("ANALYSIS_ASSERT_ANCHOR_NOT_FOUND")
source = source.replace(old_analysis_assert, new_analysis_assert, 1)

old_wazuh_assert = """        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
"""
new_wazuh_assert = """        self.assertIn("policy_decision", body)
        self.assertIn("report", body)
        self.assertEqual(
            body["report"]["summary"],
            "HTTP integration security report",
        )
        self.assertEqual(body["report"]["requested_language"], "ja")
        self.assertEqual(body["report"]["event_count"], 1)
        self.assertTrue(body["report"]["policy_allowed"])
        self.assertTrue(body["policy_decision"]["allowed"])
"""

if old_wazuh_assert not in source:
    raise SystemExit("WAZUH_ASSERT_ANCHOR_NOT_FOUND")
source = source.replace(old_wazuh_assert, new_wazuh_assert, 1)

path.write_text(source)
print("HTTP_REPORT_ASSERTIONS_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_analysis_api
