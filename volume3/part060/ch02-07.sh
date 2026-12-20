# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.5 Testing with the Fixed Application
# Run on: VM 230
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: PATCHED APPLICATION VALIDATION TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
import httpx
from pydantic import BaseModel, ConfigDict, Field
from app.main import app

class ProbeRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    events: list[str] = Field(min_length=1, max_length=100)

async def temporary_probe(payload: ProbeRequest):
    return {"accepted": True}

app.add_api_route(
    "/__isolated_validation_probe",
    temporary_probe,
    methods=["POST"],
)

async def main():
    transport = httpx.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx.AsyncClient(
        transport=transport,
        base_url="http://isolated.test",
    ) as client:
        response = await client.post(
            "/__isolated_validation_probe",
            json={
                "events": [],
                "internal_probe": "VALIDATION_SECRET_MARKER",
            },
        )

    text = response.text
    try:
        data = response.json()
    except ValueError:
        data = None

    print("HTTP_STATUS=", response.status_code)
    print("RESPONSE=", json.dumps(data, ensure_ascii=False))
    print("SECRET_MARKER_IN_RESPONSE=", "VALIDATION_SECRET_MARKER" in text)
    print("EXTRA_FIELD_IN_RESPONSE=", "internal_probe" in text)
    print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)

    passed = (
        response.status_code == 422
        and data == {"detail": "Invalid request"}
        and "VALIDATION_SECRET_MARKER" not in text
        and "internal_probe" not in text
        and "Traceback" not in text
    )
    print("PATCHED_APPLICATION_TEST=", "PASS" if passed else "FAIL")

asyncio.run(main())
PY

echo
echo "PRODUCTION_SERVICE_RESTARTED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "EXTERNAL_NETWORK_REQUESTS=NO"
