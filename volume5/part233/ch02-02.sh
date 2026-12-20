# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 2: Delivery and SMTP
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

path = Path("app/services/smtp_notification.py")
source = path.read_text()
start = source.index("def build_message(")
end = source.index("\n\ndef send_notification(", start)

replacement = '''def build_message(
    event: Mapping,
    sender: str,
    recipient: str,
) -> EmailMessage:
    message = EmailMessage()
    message["From"] = sender
    message["To"] = recipient

    event_type = event.get("event_type")
    if event_type is not None:
        labels = {
            "claim_unknown": "Claim response unconfirmed",
            "claim_recovery_required": "Claim requires recovery",
            "claim_recovered_after_unknown": "Claim response confirmed / recovered",
        }
        event_type = str(event_type)
        if event_type not in labels:
            raise ValueError("Invalid Claim notification event")
        try:
            payload = json.loads(str(event["payload"]))
        except (TypeError, ValueError) as exc:
            raise ValueError("Invalid Claim notification payload") from exc
        if not isinstance(payload, dict):
            raise ValueError("Invalid Claim notification payload")

        claim_id = str(event["claim_id"])
        operation_id = str(event["operation_id"])
        occurred_at = str(event["occurred_at"])
        message["Subject"] = (
            f"[AI Defense Manager] {labels[event_type]}: {claim_id}"
        )
        message.set_content(
            "\\n".join([
                "AI Defense Manager firewall Claim notification",
                "",
                f"Event: {event_type}",
                f"Claim ID: {claim_id}",
                f"Operation ID: {operation_id}",
                f"Occurred at: {occurred_at}",
                f"Details: {json.dumps(payload, ensure_ascii=True, sort_keys=True)}",
                "",
                "This message was generated automatically.",
            ])
        )
        return message

    dependency = str(event["dependency"])
    current = str(event["current_status"])
    occurred_at = str(event["occurred_at"])

    if current not in {"up", "down"}:
        raise ValueError("Invalid notification status")
    if dependency not in {"database", "ollama", "wazuh_relay"}:
        raise ValueError("Invalid dependency")

    label = "Outage" if current == "down" else "Recovered"
    message["Subject"] = f"[AI Defense Manager] {label}: {dependency}"
    message.set_content(
        "\\n".join([
            "AI Defense Manager dependency notification",
            "",
            f"Dependency: {dependency}",
            f"Previous status: {event['previous_status']}",
            f"Current status: {current}",
            f"Occurred at: {occurred_at}",
            "",
            "This message was generated automatically.",
        ])
    )
    return message
'''

path.write_text(source[:start] + replacement + source[end:])
print("SMTP_CLAIM_EVENT_SUPPORT_ADDED")
PY
