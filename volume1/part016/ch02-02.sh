# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 2: Fetching from the Relay and Converting to SecurityEvent
# Section: 2.3 wazuh_relay.py
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 2 in this part

cat > /opt/ai-defense-manager/app/services/wazuh_relay.py <<'PY'
from datetime import datetime
from pathlib import Path

import httpx

from app.core.config import settings
from app.schemas.security_event import SecurityEvent


class WazuhRelayError(Exception):
    pass


def _severity(level: int) -> str:
    if not 0 <= level <= 16:
        raise ValueError("Wazuh rule level is outside the accepted range")

    if level <= 3:
        return "info"
    if level <= 7:
        return "low"
    if level <= 11:
        return "medium"
    if level <= 14:
        return "high"
    return "critical"


def _convert_alert(alert: dict) -> SecurityEvent:
    if not isinstance(alert, dict):
        raise ValueError("Alert must be an object")

    timestamp = alert.get("timestamp")
    level = alert.get("rule.level")
    rule_id = alert.get("rule.id")
    description = alert.get("rule.description")
    agent_id = alert.get("agent.id")
    agent_name = alert.get("agent.name")
    location = alert.get("location")
    decoder = alert.get("decoder.name")

    if not isinstance(timestamp, str):
        raise ValueError("Invalid alert timestamp")
    if isinstance(level, bool) or not isinstance(level, int):
        raise ValueError("Invalid Wazuh rule level")

    observed_at = datetime.fromisoformat(timestamp.replace("Z", "+00:00"))
    if observed_at.tzinfo is None or observed_at.utcoffset() is None:
        raise ValueError("Alert timestamp must include a timezone")

    if rule_id is not None and not isinstance(rule_id, str):
        raise ValueError("Invalid rule ID")
    if description is not None and not isinstance(description, str):
        raise ValueError("Invalid rule description")
    if agent_id is not None and not isinstance(agent_id, str):
        raise ValueError("Invalid agent ID")
    if agent_name is not None and not isinstance(agent_name, str):
        raise ValueError("Invalid agent name")
    if location is not None and not isinstance(location, str):
        raise ValueError("Invalid alert location")
    if decoder is not None and not isinstance(decoder, str):
        raise ValueError("Invalid decoder name")

    category = (decoder or location or "wazuh")[:64]
    summary = (description or "Wazuh security alert")[:512]

    return SecurityEvent(
        source="wazuh",
        observed_at=observed_at,
        severity=_severity(level),
        rule_id=rule_id,
        rule_description=description[:512] if description else None,
        agent_id=agent_id,
        agent_name=agent_name,
        event_category=category,
        event_summary=summary,
    )


async def fetch_wazuh_events(
    limit: int = 50,
    since_minutes: int = 60,
) -> list[SecurityEvent]:
    if not 1 <= limit <= 100:
        raise ValueError("limit must be between 1 and 100")
    if not 1 <= since_minutes <= 1440:
        raise ValueError("since_minutes must be between 1 and 1440")

    ca_file = Path(settings.wazuh_relay_ca_file)
    token_file = Path(settings.wazuh_relay_token_file)

    if not ca_file.is_file() or not token_file.is_file():
        raise WazuhRelayError("Relay credentials are unavailable")

    try:
        token = token_file.read_text(encoding="utf-8").strip()
    except OSError as exc:
        raise WazuhRelayError("Unable to read Relay credentials") from exc

    if not token or len(token) > 512:
        raise WazuhRelayError("Relay token is invalid")

    url = (
        f"{str(settings.wazuh_relay_base_url).rstrip('/')}"
        "/v1/alerts"
    )

    try:
        async with httpx.AsyncClient(
            verify=str(ca_file),
            timeout=settings.wazuh_relay_timeout_seconds,
            follow_redirects=False,
        ) as client:
            response = await client.get(
                url,
                params={
                    "limit": limit,
                    "since_minutes": since_minutes,
                },
                headers={"Authorization": f"Bearer {token}"},
            )
            response.raise_for_status()
            payload = response.json()

        alerts = payload.get("alerts")
        if not isinstance(alerts, list):
            raise WazuhRelayError("Relay returned an invalid response")

        if len(alerts) > limit:
            raise WazuhRelayError("Relay returned more alerts than requested")

        return [_convert_alert(alert) for alert in alerts]

    except WazuhRelayError:
        raise
    except (httpx.HTTPError, ValueError, TypeError, KeyError) as exc:
        raise WazuhRelayError("Wazuh Relay retrieval or validation failed") from exc
PY
