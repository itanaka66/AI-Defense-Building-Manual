# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 1: The Wazuh API Tests
# Section: 1.2 A Temporary DB and Real Tokens
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: change the Wazuh API tests to a temporary DB and real tokens
# Changes: only setUp of the shadow test file

/opt/ai-defense-manager/venv/bin/python -c '
from pathlib import Path

p = Path("/var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py")
s = p.read_text()
old = """    def setUp(self):
        self.event = SecurityEvent(
            event_id=uuid4(),
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            rule_id="5710",
            agent_id="001",
            agent_name="worker-01",
            event_category="authentication",
            event_summary="SSH authentication failure",
        )
        self.headers = {"Authorization": "Bearer test-token"}
"""
new = """    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="wazuh-api-edges-"
        )
        self.addCleanup(self.temp_dir.cleanup)
        self.db_path = Path(self.temp_dir.name) / "isolated.db"

        self.history_patch = patch.object(
            analysis_history, "DB_PATH", self.db_path
        )
        self.token_patch = patch.object(
            api_tokens, "DB_PATH", self.db_path
        )
        self.history_patch.start()
        self.addCleanup(self.history_patch.stop)
        self.token_patch.start()
        self.addCleanup(self.token_patch.stop)

        analysis_history.initialize_database()
        api_tokens.initialize_api_token_store()

        _, self.read_token = api_tokens.issue_token(
            "wazuh-api-edges-read",
            {"read"},
            1,
        )
        _, self.analyze_token = api_tokens.issue_token(
            "wazuh-api-edges-analyze",
            {"analyze"},
            1,
            principal_id="wazuh-api-edges-operator",
        )
        self.read_headers = {
            "Authorization": f"Bearer {self.read_token}"
        }
        self.headers = {
            "Authorization": f"Bearer {self.analyze_token}"
        }

        self.event = SecurityEvent(
            event_id=uuid4(),
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            rule_id="5710",
            agent_id="001",
            agent_name="worker-01",
            event_category="authentication",
            event_summary="SSH authentication failure",
        )
"""
if s.count(old) != 1:
    raise SystemExit("Expected setUp block was not found exactly once")
p.write_text(s.replace(old, new, 1))
print("setUp block replaced")
'
