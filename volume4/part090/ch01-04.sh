# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 1: Building the Sending Component and the Worker
# Section: 1.2 Building Them
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager
set -e

echo "===== BACKUP TARGET FILES ====="
STAMP=$(date +%Y%m%d-%H%M%S)
mkdir -p "/root/aidm-smtp-backup-$STAMP"
cp -a app/core/config.py app/services/notification_outbox.py \
  "/root/aidm-smtp-backup-$STAMP/"
echo "BACKUP=/root/aidm-smtp-backup-$STAMP"

echo
echo "===== ADD SMTP SETTINGS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/core/config.py")
s = p.read_text()
if "smtp_host:" not in s:
    s = s.replace(
        '    wazuh_relay_timeout_seconds: int = Field(default=15, ge=1, le=60)\n',
        '''    wazuh_relay_timeout_seconds: int = Field(default=15, ge=1, le=60)

    # SMTP notifications are disabled until explicitly configured.
    smtp_enabled: bool = False
    smtp_host: str = "192.168.0.155"
    smtp_port: int = Field(default=587, ge=1, le=65535)
    smtp_username: str | None = None
    smtp_password: str | None = None
    smtp_from: str | None = None
    smtp_to: str | None = None
    smtp_timeout_seconds: int = Field(default=15, ge=1, le=60)
'''
    )
    p.write_text(s)
PY

echo
echo "===== CREATE SMTP SENDER ====="
cat > app/services/smtp_notification.py <<'PY'
"""SMTP notification delivery with mandatory STARTTLS verification."""

import json
import smtplib
import ssl
from email.message import EmailMessage
from typing import Mapping


def build_message(
    event: Mapping,
    sender: str,
    recipient: str,
) -> EmailMessage:
    dependency = str(event["dependency"])
    current = str(event["current_status"])
    occurred_at = str(event["occurred_at"])

    if current not in {"up", "down"}:
        raise ValueError("Invalid notification status")
    if dependency not in {"database", "ollama", "wazuh_relay"}:
        raise ValueError("Invalid dependency")

    label = "Failure" if current == "down" else "Recovered"
    message = EmailMessage()
    message["From"] = sender
    message["To"] = recipient
    message["Subject"] = f"[AI Defense Manager] {label}: {dependency}"
    message.set_content(
        "\n".join([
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


def send_notification(
    event: Mapping,
    *,
    host: str,
    port: int,
    sender: str,
    recipient: str,
    username: str | None = None,
    password: str | None = None,
    timeout: int = 15,
) -> None:
    if not host or not sender or not recipient:
        raise ValueError("SMTP host, sender and recipient are required")
    if bool(username) != bool(password):
        raise ValueError("SMTP username and password must be configured together")

    message = build_message(event, sender, recipient)
    context = ssl.create_default_context()

    with smtplib.SMTP(host, port, timeout=timeout) as client:
        client.ehlo()
        if not client.has_extn("starttls"):
            raise smtplib.SMTPNotSupportedError("STARTTLS is required")
        client.starttls(context=context)
        client.ehlo()
        if username:
            client.login(username, password)
        client.send_message(message)
PY

echo
echo "===== CREATE OUTBOX WORKER ====="
cat > app/services/notification_worker.py <<'PY'
"""One-shot notification outbox worker."""

from datetime import datetime, timezone
from pathlib import Path

from app.core.config import settings
from app.services.notification_outbox import (
    claim_due_notifications,
    mark_notification_failed,
    mark_notification_sent,
)
from app.services.smtp_notification import send_notification


def _now() -> str:
    return datetime.now(timezone.utc).isoformat()


def run_notification_worker(db_path: Path, limit: int = 10) -> dict:
    if not settings.smtp_enabled:
        return {"status": "disabled", "claimed": 0, "sent": 0, "failed": 0}

    required = (settings.smtp_from, settings.smtp_to, settings.smtp_host)
    if not all(required):
        return {"status": "configuration_error", "claimed": 0,
                "sent": 0, "failed": 0}

    claimed = claim_due_notifications(
        db_path, _now(), limit=limit, lease_seconds=120
    )
    sent = 0
    failed = 0

    for event in claimed:
        try:
            send_notification(
                event,
                host=settings.smtp_host,
                port=settings.smtp_port,
                sender=settings.smtp_from,
                recipient=settings.smtp_to,
                username=settings.smtp_username,
                password=settings.smtp_password,
                timeout=settings.smtp_timeout_seconds,
            )
        except Exception as exc:
            # Store only the exception class; never persist credentials or
            # server response text in the outbox.
            mark_notification_failed(
                db_path,
                event["id"],
                event["lease_token"],
                "smtp_" + type(exc).__name__.lower(),
                _now(),
            )
            failed += 1
        else:
            mark_notification_sent(
                db_path, event["id"], event["lease_token"], _now()
            )
            sent += 1

    return {
        "status": "ok",
        "claimed": len(claimed),
        "sent": sent,
        "failed": failed,
    }
PY

echo
echo "===== CREATE ONE-SHOT CLI ====="
cat > app/cli/notification_worker.py <<'PY'
"""Run one notification outbox delivery pass."""

import argparse
import json
from pathlib import Path

from app.services.notification_worker import run_notification_worker


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--db-path", required=True, type=Path)
    parser.add_argument("--limit", type=int, default=10)
    args = parser.parse_args()

    if not args.db_path.is_file():
        parser.error("Database file does not exist")
    if not 1 <= args.limit <= 100:
        parser.error("--limit must be between 1 and 100")

    result = run_notification_worker(args.db_path, args.limit)
    print(json.dumps(result, ensure_ascii=False))
    return 0 if result["status"] in {"ok", "disabled"} else 2


if __name__ == "__main__":
    raise SystemExit(main())
PY

echo
echo "===== CREATE SMTP UNIT TESTS ====="
cat > tests/test_smtp_notification.py <<'PY'
import smtplib
import unittest
from email import message_from_string
from unittest.mock import MagicMock, patch

from app.services.smtp_notification import (
    build_message,
    send_notification,
)


EVENT = {
    "dependency": "ollama",
    "previous_status": "up",
    "current_status": "down",
    "occurred_at": "2026-11-27T12:00:00+00:00",
}


class TestSMTPNotification(unittest.TestCase):
    def test_message_contains_incident_details(self):
        msg = build_message(EVENT, "aidm@example.test", "ops@example.test")
        self.assertEqual(msg["From"], "aidm@example.test")
        self.assertEqual(msg["To"], "ops@example.test")
        self.assertIn("Failure", msg["Subject"])
        self.assertIn("ollama", msg.get_content())
        self.assertIn("2026-11-27", msg.get_content())

    @patch("app.services.smtp_notification.smtplib.SMTP")
    @patch("app.services.smtp_notification.ssl.create_default_context")
    def test_starttls_and_send(self, mock_context, mock_smtp):
        client = MagicMock()
        client.has_extn.return_value = True
        mock_smtp.return_value.__enter__.return_value = client

        send_notification(
            EVENT,
            host="smtp.example.test",
            port=587,
            sender="aidm@example.test",
            recipient="ops@example.test",
        )

        client.starttls.assert_called_once_with(context=mock_context.return_value)
        client.send_message.assert_called_once()
        client.login.assert_not_called()

    @patch("app.services.smtp_notification.smtplib.SMTP")
    def test_starttls_is_mandatory(self, mock_smtp):
        client = MagicMock()
        client.has_extn.return_value = False
        mock_smtp.return_value.__enter__.return_value = client

        with self.assertRaises(smtplib.SMTPNotSupportedError):
            send_notification(
                EVENT,
                host="smtp.example.test",
                port=587,
                sender="aidm@example.test",
                recipient="ops@example.test",
            )
        client.send_message.assert_not_called()

    @patch("app.services.smtp_notification.smtplib.SMTP")
    def test_authentication_requires_both_values(self, mock_smtp):
        with self.assertRaises(ValueError):
            send_notification(
                EVENT,
                host="smtp.example.test",
                port=587,
                sender="aidm@example.test",
                recipient="ops@example.test",
                username="user",
            )
        mock_smtp.assert_not_called()

    def test_invalid_status_rejected(self):
        event = dict(EVENT, current_status="unknown")
        with self.assertRaises(ValueError):
            build_message(event, "a@example.test", "b@example.test")


if __name__ == "__main__":
    unittest.main()
PY

echo
echo "===== RUN SMTP UNIT TESTS ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_smtp_notification -v

echo
echo "===== VERIFY IMPORTS AND CONFIG DEFAULTS ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.core.config import settings
from app.services.notification_worker import run_notification_worker
print("SMTP_ENABLED_DEFAULT:", settings.smtp_enabled)
print("SMTP_HOST_DEFAULT:", settings.smtp_host)
print("WORKER_IMPORT: OK")
PY

echo
echo "===== COMPLETE ====="
