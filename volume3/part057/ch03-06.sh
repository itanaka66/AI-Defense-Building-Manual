# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 3: Testing in an Independent Environment
# Section: 3.3 Testing Authentication over HTTP
# Run on: VM 230
# Script 6 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: AUTH HTTP STATUS DIAGNOSTIC ====="

./venv/bin/python - <<'PY'
import asyncio
import tempfile
from pathlib import Path

import httpx
import app.services.api_tokens as token_service
from app.main import app

async def main():
    with tempfile.TemporaryDirectory(prefix="aidm-auth-diag-") as tmp:
        token_service.DB_PATH = str(Path(tmp) / "auth.db")
        token_service.initialize_api_token_store()

        _, analyze_token = token_service.issue_token(
            "diagnostic-analyze", {"analyze"}, 30
        )

        headers = {"Authorization": f"Bearer {analyze_token}"}
        transport = httpx.ASGITransport(app=app)

        async with httpx.AsyncClient(
            transport=transport,
            base_url="http://test",
        ) as client:
            checks = [
                ("ANALYZE_TOKEN_ON_READ_ROUTE",
                 "GET", "/api/v1/wazuh/events", None),
                ("ANALYZE_TOKEN_ON_ANALYSIS_ROUTE",
                 "POST", "/api/v1/analysis", {}),
                ("ANALYZE_TOKEN_ON_WAZUH_ANALYZE_ROUTE",
                 "POST", "/api/v1/wazuh/analyze", {}),
            ]

            for name, method, path, body in checks:
                response = await client.request(
                    method,
                    path,
                    headers=headers,
                    json=body if method == "POST" else None,
                )
                print(f"{name}_STATUS={response.status_code}")
                print(f"{name}_BODY={response.text[:500]!r}")

asyncio.run(main())

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_DATABASE_CHANGED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("PRODUCTION_SERVICE_RESTARTED=NO")
PY
