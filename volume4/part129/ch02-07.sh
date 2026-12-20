# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 2: The Security Analysis API Tests
# Section: 2.3 HTTP Tests
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add temporary DB and authentication token setup for the HTTP tests
# Changes: only setUp/tearDown of the shadow test file

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py")
source = path.read_text()

old = '''    def setUp(self):
        self.event = make_event()
        self.request_id = uuid4()
        self.event_payload = self.event.model_dump(mode="json")

    def _analysis_payload(self):
'''

new = '''    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="security-analysis-http-"
        )
        self.db_path = Path(self.temp_dir.name) / "isolated.db"

        self.history_patch = patch.object(
            analysis_history, "DB_PATH", self.db_path
        )
        self.token_patch = patch.object(
            api_tokens, "DB_PATH", self.db_path
        )
        self.history_patch.start()
        self.token_patch.start()

        analysis_history.initialize_database()
        api_tokens.initialize_api_token_store()

        _, self.analyze_token = api_tokens.issue_token(
            "security-analysis-http-analyze",
            {"analyze"},
            1,
            principal_id="security-analysis-http-operator",
        )
        _, self.read_token = api_tokens.issue_token(
            "security-analysis-http-read",
            {"read"},
            1,
            principal_id="security-analysis-http-reader",
        )
        self.analyze_headers = {
            "Authorization": f"Bearer {self.analyze_token}"
        }
        self.read_headers = {
            "Authorization": f"Bearer {self.read_token}"
        }

        self.event = make_event()
        self.request_id = uuid4()
        self.event_payload = self.event.model_dump(mode="json")

    def tearDown(self):
        self.token_patch.stop()
        self.history_patch.stop()
        self.temp_dir.cleanup()

    def _analysis_payload(self):
'''

if source.count(old) != 1:
    raise SystemExit("Stopped: replacement target is not exactly one place. File not changed.")

path.write_text(source.replace(old, new, 1))
print("setUp/tearDown replacement: OK")
PY
