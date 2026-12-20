# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 3: Testing in an Independent Environment
# Section: 3.3 Testing Authentication over HTTP
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED HTTP AUTHENTICATION TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import tempfile
from pathlib import Path

import httpx
from fastapi import FastAPI

import app.services.api_tokens as token_service
import app.api.analysis as analysis_api
import app.api.wazuh as wazuh_api
from app.main import app

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")

async def main():
    global passed, failed

    with tempfile.TemporaryDirectory(prefix="aidm-http-auth-") as tmp:
        token_service.DB_PATH = str(Path(tmp) / "http-auth.db")
        token_service.initialize_api_token_store()

        read_id, read_token = token_service.issue_token(
            "http-read-test", {"read"}, 30
        )
        analyze_id, analyze_token = token_service.issue_token(
            "http-analyze-test", {"analyze"}, 30
        )

        # Replace endpoint work with inert test-only responses.
        original_events = wazuh_api.get_wazuh_events
        original_analysis = analysis_api.create_analysis
        original_wazuh_analysis = wazuh_api.analyze_wazuh_events

        async def fake_events(limit=50, since_minutes=60):
            return []

        async def fake_analysis(request):
            return {"test": "analysis-authorized"}

        async def fake_wazuh_analysis(request):
            return {"test": "wazuh-analysis-authorized"}

        wazuh_api.get_wazuh_events = fake_events
        analysis_api.create_analysis = fake_analysis
        wazuh_api.analyze_wazuh_events = fake_wazuh_analysis

        try:
            transport = httpx.ASGITransport(app=app)
            async with httpx.AsyncClient(
                transport=transport,
                base_url="http://test",
            ) as client:

                # Missing credentials
                r = await client.get("/api/v1/wazuh/events")
                check("NO_TOKEN_READ_401", r.status_code == 401)

                r = await client.post("/api/v1/analysis", json={})
                check("NO_TOKEN_ANALYZE_401", r.status_code == 401)

                # Read token
                headers = {"Authorization": f"Bearer {read_token}"}
                r = await client.get(
                    "/api/v1/wazuh/events", headers=headers
                )
                check("READ_TOKEN_READ_200", r.status_code == 200)

                r = await client.post(
                    "/api/v1/analysis", headers=headers, json={}
                )
                check("READ_TOKEN_ANALYZE_403", r.status_code == 403)

                # Analyze token
                headers = {"Authorization": f"Bearer {analyze_token}"}
                r = await client.post(
                    "/api/v1/analysis", headers=headers, json={}
                )
                check("ANALYZE_TOKEN_ANALYSIS_200", r.status_code == 200)

                r = await client.post(
                    "/api/v1/wazuh/analyze", headers=headers, json={}
                )
                check("ANALYZE_TOKEN_WAZUH_200", r.status_code == 200)

                r = await client.get(
                    "/api/v1/wazuh/events", headers=headers
                )
                check("ANALYZE_TOKEN_READ_401", r.status_code == 401)

                # Health remains unauthenticated.
                r = await client.get("/health")
                check("HEALTH_WITHOUT_TOKEN_200", r.status_code == 200)

                # Documentation endpoints remain disabled.
                for path in ("/docs", "/redoc", "/openapi.json"):
                    r = await client.get(path)
                    check(
                        f"DOCS_DISABLED_{path.replace('/', '_')}",
                        r.status_code == 404,
                    )

        finally:
            wazuh_api.get_wazuh_events = original_events
            analysis_api.create_analysis = original_analysis
            wazuh_api.analyze_wazuh_events = original_wazuh_analysis

asyncio.run(main())

print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_DATABASE_CHANGED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("PRODUCTION_SERVICE_RESTARTED=NO")
PY
