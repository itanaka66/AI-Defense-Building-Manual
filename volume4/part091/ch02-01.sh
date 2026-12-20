# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 2: Separating the Destination and the Certificate Name
# Section: 2.1 The Sending Component
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager

set -e

BACKUP="/root/aidm-smtp-tls-fix-$(date +%Y%m%d-%H%M%S)"
mkdir -m 700 "$BACKUP"
cp -a app/services/smtp_notification.py "$BACKUP/"
cp -a tests/test_smtp_notification.py "$BACKUP/"

echo "BACKUP=$BACKUP"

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
    tls_server_name: str | None = None,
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

        # Keep the TCP destination independent from the TLS certificate name.
        # smtplib uses _host for SNI and certificate hostname verification.
        if tls_server_name:
            client._host = tls_server_name

        client.starttls(context=context)
        client.ehlo()
        if username:
            client.login(username, password)
        client.send_message(message)
PY

cat > tests/test_smtp_notification.py <<'PY'
import smtplib
import unittest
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
        smtp_context = mock_smtp.return_value.__enter__.return_value
        smtp_context.has_extn.return_value = True

        send_notification(
            EVENT,
            host="smtp.example.test",
            port=587,
            sender="aidm@example.test",
            recipient="ops@example.test",
        )

        smtp_context.starttls.assert_called_once_with(
            context=mock_context.return_value
        )
        smtp_context.send_message.assert_called_once()
        smtp_context.login.assert_not_called()

    @patch("app.services.smtp_notification.smtplib.SMTP")
    def test_tls_server_name_is_set_before_starttls(self, mock_smtp):
        client = mock_smtp.return_value.__enter__.return_value
        client.has_extn.return_value = True

        def check_tls_name(context):
            self.assertEqual(client._host, "smtp-relay.example.test")

        client.starttls.side_effect = check_tls_name

        send_notification(
            EVENT,
            host="192.0.2.10",
            port=587,
            sender="aidm@example.test",
            recipient="ops@example.test",
            tls_server_name="smtp-relay.example.test",
        )

        client.starttls.assert_called_once()
        client.send_message.assert_called_once()

    @patch("app.services.smtp_notification.smtplib.SMTP")
    def test_starttls_is_mandatory(self, mock_smtp):
        client = mock_smtp.return_value.__enter__.return_value
        client.has_extn.return_value = False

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
echo "===== SMTP TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_smtp_notification -v
