# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 4: Strengthening the IP Blocking Conditions
# Section: 4.3 Adding the Conditions
# Run on: VM 230
# Script 4 of chapter 4 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

"$ROOT/venv/bin/python" - <<'PY'
from pathlib import Path

policy_path = Path("app/agents/defense_policy.py")
test_path = Path("tests/test_defense_policy_agent.py")

policy = policy_path.read_text()
tests = test_path.read_text()

old_import = "from dataclasses import dataclass\n"
new_import = "from dataclasses import dataclass\nfrom ipaddress import ip_address\n"

old_policy = '''            if not matching_cluster:
                return DefensePolicyDecision(
                    False,
                    "IP blocking evidence must belong to one correlated incident",
                )

        try:
'''
new_policy = '''            if not matching_cluster:
                return DefensePolicyDecision(
                    False,
                    "IP blocking evidence must belong to one correlated incident",
                )

            evidence_events = [
                event for event in request.events
                if event.event_id in evidence_set
            ]
            if any(event.severity not in self.BLOCK_SEVERITIES for event in evidence_events):
                return DefensePolicyDecision(
                    False,
                    "IP blocking evidence events must all be high or critical",
                )

            target_ip = str(ip_address(proposal.target_ip))
            matching_source_ip_count = sum(
                event.source_ip is not None
                and str(ip_address(event.source_ip)) == target_ip
                for event in evidence_events
            )
            if matching_source_ip_count < 2:
                return DefensePolicyDecision(
                    False,
                    "IP blocking requires at least two evidence events from the target source IP",
                )

        try:
'''

old_fixture = '''                severity="high",
                agent_id="agent-1",
'''
new_fixture = '''                severity="high",
                source_ip="8.8.8.8",
                agent_id="agent-1",
'''

if old_import not in policy:
    raise SystemExit("PATCH_ABORTED: import anchor not found")
if old_policy not in policy:
    raise SystemExit("PATCH_ABORTED: policy anchor not found")
if old_fixture not in tests:
    raise SystemExit("PATCH_ABORTED: test fixture anchor not found")

policy = policy.replace(old_import, new_import, 1)
policy = policy.replace(old_policy, new_policy, 1)
tests = tests.replace(old_fixture, new_fixture, 1)

new_tests = '''
    def test_block_rejects_low_severity_evidence_event(self):
        events = [
            self.events[0],
            self.events[1].model_copy(update={"severity": "low"}),
        ]
        request = AIAnalysisRequest(events=events)
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIsNone(result.action_proposal)
        self.assertIn("evidence events", result.reason)

    def test_block_rejects_target_ip_not_matching_evidence(self):
        events = [
            self.events[0],
            self.events[1].model_copy(update={"source_ip": "1.1.1.1"}),
        ]
        request = AIAnalysisRequest(events=events)
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIsNone(result.action_proposal)
        self.assertIn("target source IP", result.reason)

    def test_block_requires_two_matching_source_ips(self):
        events = [
            self.events[0],
            self.events[1].model_copy(update={"source_ip": "1.1.1.1"}),
        ]
        request = AIAnalysisRequest(events=events)
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIsNone(result.action_proposal)
        self.assertIn("at least two evidence events", result.reason)

'''

anchor = '''    def test_unknown_correlation_event_is_rejected(self):
'''
if anchor not in tests:
    raise SystemExit("PATCH_ABORTED: test insertion anchor not found")

tests = tests.replace(anchor, new_tests + anchor, 1)

policy_path.write_text(policy)
test_path.write_text(tests)

print("POLICY_FILE_UPDATED=YES")
print("TEST_FILE_UPDATED=YES")
print("MODIFIED_FILES=2")
PY
PATCH_RC=$?
if [ "$PATCH_RC" -ne 0 ]; then
    echo "PATCH_EXIT=$PATCH_RC"
    exit "$PATCH_RC"
fi

echo
echo "===== 1. TARGETED DEFENSE POLICY TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    tests.test_defense_policy_agent -v
TARGET_RC=$?
echo "TARGETED_TEST_EXIT=$TARGET_RC"

echo
echo "===== 2. FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
    -s "$ROOT/tests" -p 'test_*.py' -v
FULL_RC=$?
echo "FULL_TEST_EXIT=$FULL_RC"

echo
echo "===== 3. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
    app/agents/defense_policy.py \
    tests/test_defense_policy_agent.py

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p NRestarts --no-pager

echo
echo "TARGETED_AND_FULL_TESTS_COMPLETE"
