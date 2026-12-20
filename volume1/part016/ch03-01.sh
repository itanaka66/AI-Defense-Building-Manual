# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 3: The Fetch API
# Section: 3.1 wazuh.py (Fetch Only)
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 3 in this part

cat > /opt/ai-defense-manager/app/api/wazuh.py <<'PY'
from fastapi import APIRouter, HTTPException, Query

from app.schemas.security_event import SecurityEvent
from app.services.wazuh_relay import WazuhRelayError, fetch_wazuh_events

router = APIRouter(prefix="/api/v1/wazuh", tags=["Wazuh"])


@router.get("/events", response_model=list[SecurityEvent])
async def get_wazuh_events(
    limit: int = Query(default=50, ge=1, le=100),
    since_minutes: int = Query(default=60, ge=1, le=1440),
) -> list[SecurityEvent]:
    try:
        return await fetch_wazuh_events(
            limit=limit,
            since_minutes=since_minutes,
        )
    except WazuhRelayError as exc:
        raise HTTPException(
            status_code=502,
            detail="Wazuh alert retrieval or validation failed",
        ) from exc
PY
