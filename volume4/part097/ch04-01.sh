# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 97 — Chapter 4: Checking the Report over HTTP
# Section: 4.1 The Report HTTP Test
# Run on: VM 230
# Script 1 of chapter 4 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
TOKEN_FILE="$SHADOW/data/test-analyze-token.txt"
FIXTURE="$SHADOW/data/security_analysis_test_fixtures.py"

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" TOKEN_FILE="$TOKEN_FILE" FIXTURE="$FIXTURE" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib.util
import os
from pathlib import Path
from unittest.mock import AsyncMock, patch
from uuid import uuid4

os.chdir("/var/tmp/ai-defense-manager-shadow")

spec = importlib.util.spec_from_file_location(
    "security_analysis_test_fixtures", os.environ["FIXTURE"]
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

import app.main
from fastapi.testclient import TestClient

token = Path(os.environ["TOKEN_FILE"]).read_text(encoding="ascii").strip()
event = module.make_event()
request_id = uuid4()
result = module.make_result(event.event_id, request_id)

orchestrator = type(
    "MockOrchestrator", (),
    {"analyze": AsyncMock(return_value=result)},
)()

payload = {
    "request_id": str(request_id),
    "events": [event.model_dump(mode="json")],
    "analysis_context": "Isolated HTTP integration test",
    "requested_language": "ja",
}

with (
    TestClient(app.main.app) as client,
    patch("app.api.analysis.SecurityAnalysisOrchestrator",
          return_value=orchestrator),
    patch("app.api.analysis.save_analysis") as save,
):
    response = client.post(
        "/api/v1/analysis",
        headers={"Authorization": f"Bearer {token}"},
        json=payload,
    )

assert response.status_code == 200, response.text[:1000]
report = response.json().get("report")
assert isinstance(report, dict)
assert report["event_count"] == 1
assert report["severity"] == "high"
assert report["policy_allowed"] is True
assert report["summary"] == "HTTP integration security report"
assert orchestrator.analyze.await_count == 1
assert save.call_count == 1

print("HTTP_STATUS:", response.status_code)
print("REPORT_PRESENT: True")
print("REPORT_SERIALIZATION: PASS")
print("ORCHESTRATOR_CALL_COUNT:", orchestrator.analyze.await_count)
print("SAVE_INTERCEPTED_CALL_COUNT:", save.call_count)
print("DATABASE_PERSISTENCE_SUPPRESSED: True")
print("ISOLATED_HTTP_REPORT_TEST: PASS")
PY
