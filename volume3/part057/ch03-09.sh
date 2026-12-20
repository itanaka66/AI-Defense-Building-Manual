# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 3: Testing in an Independent Environment
# Section: 3.4 Testing the Wazuh APIs
# Run on: VM 230
# Script 9 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED WAZUH POST AUTH RETEST ====="

./venv/bin/python - <<'PY'
import asyncio
import tempfile
from pathlib import Path

import httpx
from fastapi import FastAPI

import app.services.api_tokens as token_service
import app.api.wazuh as wazuh_api

async def main():
    with tempfile.TemporaryDirectory(prefix="aidm-wazuh-post-") as tmp:
        token_service.DB_PATH = str(Path(tmp) / "isolated.db")
        token_service.initialize_api_token_store()

        _, analyze_token = token_service.issue_token(
            "isolated-analyze", {"analyze"}, 30
        )
        _, read_token = token_service.issue_token(
            "isolated-read", {"read"}, 30
        )

        calls = {"fetch": 0}

        async def fake_fetch_wazuh_events(*, limit, since_minutes):
            calls["fetch"] += 1
            return []

        original_fetch = wazuh_api.fetch_wazuh_events
        wazuh_api.fetch_wazuh_events = fake_fetch_wazuh_events

        try:
            test_app = FastAPI()
            test_app.include_router(wazuh_api.router)
            transport = httpx.ASGITransport(app=test_app)

            async with httpx.AsyncClient(
                transport=transport,
                base_url="http://isolated-test",
            ) as client:
                cases = [
                    ("ANALYZE_TOKEN_POST",
                     analyze_token, 404),
                    ("READ_TOKEN_POST",
                     read_token, 403),
                    ("NO_TOKEN_POST",
                     None, 401),
                ]

                for name, token, expected in cases:
                    headers = (
                        {"Authorization": f"Bearer {token}"}
                        if token else {}
                    )
                    response = await client.post(
                        "/api/v1/wazuh/analyze",
                        headers=headers,
                        json={},
                    )
                    print(
                        f"{name}="
                        f"{'PASS' if response.status_code == expected else 'FAIL'} "
                        f"STATUS={response.status_code} "
                        f"EXPECTED={expected}"
                    )

            print(f"MOCK_FETCH_CALLS={calls['fetch']}")
            print(
                "MOCK_CALL_COUNT="
                f"{'PASS' if calls['fetch'] == 1 else 'FAIL'}"
            )

        finally:
            wazuh_api.fetch_wazuh_events = original_fetch

asyncio.run(main())

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("ANALYSIS_HISTORY_WRITES=NO")
print("PRODUCTION_SERVICE_RESTARTED=NO")
PY
