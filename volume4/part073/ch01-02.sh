# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 1: Tests for Rejected Actions
# Section: 1.2 Adding Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== ADD REJECTED ACTION METADATA TEST ====="
"$ROOT/venv/bin/python" - <<'PY'
from pathlib import Path

path = Path("tests/test_analysis_history_policy.py")
source = path.read_text()

anchor = '\n\nif __name__ == "__main__":\n'
assert source.count(anchor) == 1, "Expected insertion point not found uniquely"

test = '''

    def test_rejected_action_metadata_never_becomes_executable(self):
        self.proposal.target_ip = "203.0.113.10"
        self.proposal.ttl_seconds = 300
        decision = DefensePolicyDecision(
            allowed=False,
            reason="Policy rejected this action",
            action_proposal=None,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            save_analysis(self.request, self.proposal, decision)

        proposal = self.rows("action_proposals")[0]
        approval = self.rows("action_approvals")[0]

        self.assertEqual(proposal["target_ip"], "203.0.113.10")
        self.assertEqual(proposal["ttl_seconds"], 300)
        self.assertEqual(proposal["status"], "rejected")
        self.assertEqual(proposal["requires_human_approval"], 1)
        self.assertEqual(approval["decision"], "rejected")
        self.assertNotEqual(proposal["status"], "pending")
        self.assertNotEqual(approval["decision"], "approved")
'''

path.write_text(source.replace(anchor, test + anchor))
PY

echo
echo "===== TARGETED HISTORY POLICY TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_analysis_history_policy -v

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== CHANGE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  tests/test_analysis_history_policy.py

echo
echo "===== DIFF ====="
git diff -- tests/test_analysis_history_policy.py || true

echo
echo "REJECTED ACTION METADATA TEST COMPLETE"
