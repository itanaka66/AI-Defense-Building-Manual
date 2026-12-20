# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.5 The Authentication Entry Point and the Response Model
# Run on: VM 230
# Script 9 of chapter 3 in this part

cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import httpx
from app.main import app

async def main():
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(
        transport=transport,
        base_url="http://testserver",
    ) as client:
        checks = [
            ("POST", "/api/v1/analysis", {}),
            ("GET", "/api/v1/wazuh/events", None),
            ("POST", "/api/v1/wazuh/analyze", {}),
        ]

        failures = 0
        for method, path, payload in checks:
            response = await client.request(
                method,
                path,
                json=payload if payload is not None else None,
            )
            ok = response.status_code == 401
            print(
                f"{method} {path}: HTTP {response.status_code}",
                "EXPECTED" if ok else "UNEXPECTED",
            )
            failures += not ok

        print("AUTH_ENTRY_CHECK:", "PASS" if failures == 0 else "FAIL")
        if failures:
            raise SystemExit(1)

asyncio.run(main())
PY
