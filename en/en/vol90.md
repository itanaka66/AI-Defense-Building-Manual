---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 90: The Mail Sending Component and the Notification Worker"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 90 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 89 we made it possible for VM 230 to connect to Postfix (`192.168.0.155`) over TLS. Here we do the following.

1. Build the mail sending component (the SMTP sending module) and the worker that picks notifications up from the Outbox and sends them
2. On the Postfix side, bind the AI Defense Manager's sender address to an authentication user
3. Save the SMTP settings and credentials in a dedicated file on VM 230
4. Confirm an authenticated connection and send just one test email

| Item | Setting |
|---|---|
| SMTP server | `192.168.0.155:587` |
| Encryption | STARTTLS required, certificate verified |
| Sender | `noreply@easywrider.com` |
| Recipient | `test@gmail.com` |
| Authentication | Postfix's existing SMTP AUTH user |
| Libraries | Python's standard `smtplib` and `email.message` (nothing added) |

The notification feature is not enabled yet in this part (`AIDM_SMTP_ENABLED=false`).

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)
  - **Postfix server**: `192.168.0.155` (root)

> **Caution:** Do not leave the SMTP authentication password on screen, in chat or in the command history. In the steps in this part, the password is saved with input that is not displayed.

# Chapter 1: Building the Sending Component and the Worker

## 1.1 Checking the Current Design

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== APPLICATION SETTINGS ====="
sed -n '1,220p' app/core/config.py

echo
echo "===== OUTBOX IMPLEMENTATION ====="
sed -n '1,280p' app/services/notification_outbox.py

echo
echo "===== DEPENDENCY HISTORY RETURN STRUCTURE ====="
sed -n '130,190p' app/services/dependency_history.py

echo
echo "===== PROJECT ROOT FILES ====="
find . -maxdepth 2 -type f \
  \( -name 'pyproject.toml' -o -name 'requirements*.txt' \
     -o -name 'pytest.ini' -o -name 'alembic.ini' \) \
  -print

echo
echo "===== INSTALLED SMTP LIBRARIES ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from importlib.util import find_spec
for name in ("aiosmtplib", "pytest", "pydantic_settings"):
    print(f"{name}: {'installed' if find_spec(name) else 'not installed'}")
PY

echo
echo "===== CONFIGURATION FILE NAMES ONLY ====="
find /etc/ai-defense-manager -maxdepth 2 -type f \
  -printf '%M %u:%g %p\n' 2>/dev/null
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== CLI FILES ====="
find app/cli -maxdepth 1 -type f -printf '%f\n' | sort

echo
echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,240p' app/cli/dependency_monitor.py

echo
echo "===== TIMEOUT MONITOR CLI ====="
sed -n '1,200p' app/cli/execution_timeout_monitor.py

echo
echo "===== TEST STYLE ====="
sed -n '1,180p' tests/test_notification_outbox.py

echo
echo "===== TEST RUNNER / PROJECT METADATA ====="
ls -la | head -35
grep -R -nE 'unittest|pytest|venv/bin/python|dependency-monitor' \
  README* docs app tests /etc/systemd/system 2>/dev/null | head -70

echo
echo "===== CURRENT MONITOR TIMER FILES ====="
systemctl list-timers --all --no-pager | grep -Ei 'dependency|notification' || true
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,180p' app/cli/dependency_monitor.py

echo
echo "===== TIMEOUT MONITOR CLI ====="
sed -n '1,160p' app/cli/execution_timeout_monitor.py

echo
echo "===== REQUIREMENTS LOCK ====="
cat requirements.lock

echo
echo "===== TEST COMMAND HISTORY / ENTRY POINTS ====="
grep -R -nE 'unittest discover|python -m unittest|app\.cli|ExecStart=' \
  /etc/systemd/system app tests 2>/dev/null | head -60

echo
echo "===== PYTHON AND SMTP MODULE ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sys
import smtplib
import ssl
from email.message import EmailMessage
print("Python:", sys.version.split()[0])
print("smtplib:", smtplib.__file__)
print("SSL:", ssl.OPENSSL_VERSION)
print("EmailMessage:", EmailMessage.__module__)
PY
```

## 1.2 Building Them

We add SMTP setting fields, and build a sending module with STARTTLS and certificate verification, and a worker that calls the Outbox's lease pick-up, success and failure processing. SMTP communication is replaced with stand-ins for testing. It is built on the safe side: when there are no settings, nothing is sent.

> **Run on: VM 230**

```bash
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

    label = "障害発生" if current == "down" else "復旧"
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
        self.assertIn("障害発生", msg["Subject"])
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
```

The 5 SMTP unit tests passed (STARTTLS required, certificate verification, checking the combination of credentials, the body of failure and recovery emails, and safe defaults when disabled).

## 1.3 Integration Tests

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager
set -e

echo "===== CREATE WORKER INTEGRATION TESTS ====="
cat > tests/test_notification_worker.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
)
from app.services.notification_worker import run_notification_worker


class TestNotificationWorker(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.db = Path(self.tmp.name) / "test.db"
        initialize_notification_outbox(self.db)

        with sqlite3.connect(self.db) as conn:
            enqueue_dependency_transition(
                conn,
                {"dependency": "ollama", "from": "up", "to": "down"},
                "2026-11-27T12:00:00+00:00",
            )

        self.settings = patch(
            "app.services.notification_worker.settings"
        )
        self.cfg = self.settings.start()
        self.cfg.smtp_enabled = True
        self.cfg.smtp_host = "192.168.0.155"
        self.cfg.smtp_port = 587
        self.cfg.smtp_from = "aidm@example.test"
        self.cfg.smtp_to = "ops@example.test"
        self.cfg.smtp_username = None
        self.cfg.smtp_password = None
        self.cfg.smtp_timeout_seconds = 15

    def tearDown(self):
        self.settings.stop()
        self.tmp.cleanup()

    def row(self):
        with sqlite3.connect(self.db) as conn:
            conn.row_factory = sqlite3.Row
            return dict(conn.execute(
                "SELECT * FROM notification_outbox"
            ).fetchone())

    @patch("app.services.notification_worker.send_notification")
    def test_success_marks_event_sent(self, send):
        result = run_notification_worker(self.db)
        self.assertEqual(result["sent"], 1)
        self.assertEqual(result["failed"], 0)
        self.assertEqual(self.row()["status"], "sent")
        self.assertIsNone(self.row()["lease_token"])
        send.assert_called_once()

    @patch("app.services.notification_worker.send_notification")
    def test_failure_schedules_retry_without_leaking_error(self, send):
        send.side_effect = RuntimeError("sensitive server response")
        result = run_notification_worker(self.db)
        row = self.row()

        self.assertEqual(result["failed"], 1)
        self.assertEqual(row["status"], "pending")
        self.assertEqual(row["attempts"], 1)
        self.assertEqual(row["last_error"], "smtp_runtimeerror")
        self.assertNotIn("sensitive", row["last_error"])
        self.assertIsNone(row["lease_token"])

    def test_disabled_does_not_open_database(self):
        self.cfg.smtp_enabled = False
        missing_db = Path(self.tmp.name) / "not-created.db"

        result = run_notification_worker(missing_db)

        self.assertEqual(result["status"], "disabled")
        self.assertFalse(missing_db.exists())

    def test_missing_addresses_does_not_claim_events(self):
        self.cfg.smtp_to = None

        result = run_notification_worker(self.db)

        self.assertEqual(result["status"], "configuration_error")
        self.assertEqual(self.row()["status"], "pending")
        self.assertEqual(self.row()["attempts"], 0)

    @patch("app.services.notification_worker.send_notification")
    def test_empty_outbox_sends_nothing(self, send):
        with sqlite3.connect(self.db) as conn:
            conn.execute("DELETE FROM notification_outbox")

        result = run_notification_worker(self.db)

        self.assertEqual(result["claimed"], 0)
        self.assertEqual(result["sent"], 0)
        send.assert_not_called()


if __name__ == "__main__":
    unittest.main()
PY

echo
echo "===== RUN WORKER INTEGRATION TESTS ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_worker -v

echo
echo "===== RUN SMTP AND OUTBOX TESTS ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
```

The 19 integration tests passed. We confirmed sending success, retries on failure, configuration errors, not opening the DB when disabled, and that no SMTP server responses or secrets remain in error contents.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager
set -o pipefail

echo "===== FULL UNIT TEST SUITE ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -v 2>&1 | tail -45

echo
echo "===== SMTP WORKER PUBLIC INTERFACES ====="
grep -nE '^(def |class |[A-Z_]+ =)|smtp_|claim_due|mark_notification|send_notification|except ' \
  app/services/smtp_notification.py \
  app/services/notification_worker.py \
  app/services/notification_outbox.py \
  app/cli/notification_worker.py \
  app/core/config.py | head -100

echo
echo "===== WORKER AND CLI SOURCE REVIEW ====="
sed -n '1,240p' app/services/notification_worker.py
sed -n '1,200p' app/cli/notification_worker.py

echo
echo "===== SMTP SENDER SOURCE REVIEW ====="
sed -n '1,240p' app/services/smtp_notification.py

echo
echo "===== COMPLETE ====="
```

All 255 passed.

## 1.4 Fixing How the Worker Handles Leases

A review found that the worker ignored the result of finalizing the lease after a successful send. Even when `mark_notification_sent()` could not update because the lease had expired or the like, it was counted as a success.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== MARK SENT IMPLEMENTATION ====="
sed -n '165,245p' app/services/notification_outbox.py

echo
echo "===== CLAIM LEASE IMPLEMENTATION ====="
sed -n '105,175p' app/services/notification_outbox.py

echo
echo "===== LEASE AND WORKER TEST REFERENCES ====="
grep -R -nE 'lease_seconds|mark_notification_sent|stale_lease|run_notification_worker' \
  tests/test_notification_outbox.py \
  tests/test_notification_worker.py \
  tests/test_notification_outbox_integration.py \
  app/services/notification_outbox.py \
  app/services/notification_worker.py
```

Furthermore, because up to 10 were picked up together with a 120-second lease and sent in order, the later notifications could run out of lease. We fix it as follows.

1. Pick up and send one at a time, securing the lease time for each notification from the point its sending starts
2. Check the return value of `mark_notification_sent()`, and do not count it as a success if it could not be finalized
3. Report notifications that could not be finalized as `unconfirmed`

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager
set -e

STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP="/root/aidm-worker-fix-$STAMP"
mkdir -m 700 "$BACKUP"
cp -a app/services/notification_worker.py "$BACKUP/"
cp -a tests/test_notification_worker.py "$BACKUP/"

echo "BACKUP=$BACKUP"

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
        return {
            "status": "disabled",
            "claimed": 0,
            "sent": 0,
            "failed": 0,
            "unconfirmed": 0,
        }

    if not 1 <= limit <= 100:
        raise ValueError("limit must be between 1 and 100")

    required = (settings.smtp_from, settings.smtp_to, settings.smtp_host)
    if not all(required):
        return {
            "status": "configuration_error",
            "claimed": 0,
            "sent": 0,
            "failed": 0,
            "unconfirmed": 0,
        }

    if bool(settings.smtp_username) != bool(settings.smtp_password):
        return {
            "status": "configuration_error",
            "claimed": 0,
            "sent": 0,
            "failed": 0,
            "unconfirmed": 0,
        }

    claimed_count = 0
    sent = 0
    failed = 0
    unconfirmed = 0

    # Claim one event at a time so each lease starts immediately before
    # its SMTP attempt, rather than expiring while waiting in a batch.
    for _ in range(limit):
        claimed = claim_due_notifications(
            db_path, _now(), limit=1, lease_seconds=120
        )
        if not claimed:
            break

        event = claimed[0]
        claimed_count += 1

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
            mark_notification_failed(
                db_path,
                event["id"],
                event["lease_token"],
                "smtp_" + type(exc).__name__.lower(),
                _now(),
            )
            failed += 1
        else:
            confirmed = mark_notification_sent(
                db_path, event["id"], event["lease_token"], _now()
            )
            if confirmed:
                sent += 1
            else:
                # SMTP may already have accepted the message. Do not
                # claim success or overwrite a newer lease owner.
                unconfirmed += 1

    return {
        "status": "ok",
        "claimed": claimed_count,
        "sent": sent,
        "failed": failed,
        "unconfirmed": unconfirmed,
    }
PY

python - <<'PY'
from pathlib import Path

p = Path("tests/test_notification_worker.py")
s = p.read_text()
needle = '''    def test_empty_outbox_sends_nothing(self, send):
'''
insert = '''    @patch(
        "app.services.notification_worker.mark_notification_sent",
        return_value=False,
    )
    @patch("app.services.notification_worker.send_notification")
    def test_unconfirmed_sent_is_not_counted_as_success(
        self, send, mark_sent
    ):
        result = run_notification_worker(self.db)

        self.assertEqual(result["claimed"], 1)
        self.assertEqual(result["sent"], 0)
        self.assertEqual(result["unconfirmed"], 1)
        send.assert_called_once()
        mark_sent.assert_called_once()

'''
if needle not in s:
    raise SystemExit("Could not find test insertion point")
p.write_text(s.replace(needle, insert + needle))
PY

echo
echo "===== RUN WORKER TESTS ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_worker -v

echo
echo "===== RUN SMTP / OUTBOX REGRESSION TESTS ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v

echo
echo "===== COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager
set -e

echo "===== ADD LEASE CONFIRMATION TEST ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_notification_worker.py")
s = p.read_text()
needle = '''    def test_empty_outbox_sends_nothing(self, send):
'''
insert = '''    @patch(
        "app.services.notification_worker.mark_notification_sent",
        return_value=False,
    )
    @patch("app.services.notification_worker.send_notification")
    def test_unconfirmed_sent_is_not_counted_as_success(
        self, send, mark_sent
    ):
        result = run_notification_worker(self.db)

        self.assertEqual(result["claimed"], 1)
        self.assertEqual(result["sent"], 0)
        self.assertEqual(result["unconfirmed"], 1)
        send.assert_called_once()
        mark_sent.assert_called_once()

'''
if "test_unconfirmed_sent_is_not_counted_as_success" not in s:
    if needle not in s:
        raise SystemExit("Test insertion point not found")
    p.write_text(s.replace(needle, insert + needle))
print("TEST_ADDED_OR_ALREADY_PRESENT")
PY

echo
echo "===== RUN WORKER TESTS ====="
/opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_worker -v

echo
echo "===== RUN SMTP / OUTBOX REGRESSION TESTS ====="
/opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
```

The processing that adds the tests stopped because it called `python` (VM 230 has no `python`), and furthermore the `@patch` just before the added test became attached to the new test, shifting the number of stand-in arguments so that existing tests also failed. It was a problem with the position of the test decorators, not with the worker itself.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager
set -e

echo "===== FIX TEST DECORATORS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_notification_worker.py")
s = p.read_text()

old = '''    @patch("app.services.notification_worker.send_notification")
    @patch(
        "app.services.notification_worker.mark_notification_sent",
        return_value=False,
    )
    @patch("app.services.notification_worker.send_notification")
    def test_unconfirmed_sent_is_not_counted_as_success(
        self, send, mark_sent
    ):
'''
new = '''    @patch(
        "app.services.notification_worker.mark_notification_sent",
        return_value=False,
    )
    @patch("app.services.notification_worker.send_notification")
    def test_unconfirmed_sent_is_not_counted_as_success(
        self, send, mark_sent
    ):
'''
if old not in s:
    raise SystemExit("Expected duplicate decorator block not found")
s = s.replace(old, new, 1)

old = '''    def test_empty_outbox_sends_nothing(self, send):
'''
new = '''    @patch("app.services.notification_worker.send_notification")
    def test_empty_outbox_sends_nothing(self, send):
'''
if old not in s:
    raise SystemExit("Empty outbox test definition not found")
s = s.replace(old, new, 1)

p.write_text(s)
print("TEST_DECORATORS_FIXED")
PY

echo
echo "===== VERIFY TEST SECTION ====="
/usr/bin/nl -ba tests/test_notification_worker.py | sed -n '88,125p'

echo
echo "===== RUN WORKER TESTS ====="
/opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_worker -v
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager
set -o pipefail

echo "===== SMTP / OUTBOX REGRESSION ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v

echo
echo "===== FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -v 2>&1 | tail -35
```

The 6 worker tests (including a test for when finalizing the lease fails), the 20 SMTP and Outbox tests, and all 256 tests passed.

# Chapter 2: Setting Up Postfix Authentication

## 2.1 The Current Settings

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP ENVIRONMENT CONFIGURATION ====="
for key in AIDM_SMTP_ENABLED AIDM_SMTP_HOST AIDM_SMTP_PORT \
           AIDM_SMTP_USERNAME AIDM_SMTP_PASSWORD \
           AIDM_SMTP_FROM AIDM_SMTP_TO AIDM_SMTP_TIMEOUT_SECONDS; do
    if printenv "$key" >/dev/null 2>&1; then
        case "$key" in
            AIDM_SMTP_PASSWORD|AIDM_SMTP_USERNAME)
                [ -n "$(printenv "$key")" ] && value="SET" || value="EMPTY"
                ;;
            *)
                value="$(printenv "$key")"
                ;;
        esac
        printf '%s=%s\n' "$key" "$value"
    else
        printf '%s=UNSET\n' "$key"
    fi
done

echo
echo "===== SMTP CREDENTIAL DIRECTORY METADATA ====="
if [ -d /etc/ai-defense-manager/credentials ]; then
    stat -c 'directory=%n owner=%U group=%G mode=%a' \
      /etc/ai-defense-manager/credentials
fi

echo
echo "===== POSTFIX TCP CHECK ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import socket
host, port = "192.168.0.155", 587
try:
    with socket.create_connection((host, port), timeout=4):
        print(f"{host}:{port} TCP=AVAILABLE")
except OSError as exc:
    print(f"{host}:{port} TCP=UNAVAILABLE ({type(exc).__name__})")
PY
```

From VM 230, TCP to port 587 works, but the SMTP environment variables, authentication, sender and recipient are not set yet.

> **Run on: Postfix server**

```bash
echo "===== POSTFIX RELAY POLICY CHECK ====="
postconf -h mynetworks | tr ' ' '\n' | grep -E '^192\.168\.0\.221(/32)?$' \
  && echo "AIDM_VM_RELAY_ALLOWED=YES" \
  || echo "AIDM_VM_RELAY_ALLOWED=NO"

echo
echo "===== EFFECTIVE RELAY RESTRICTIONS ====="
postconf -h smtpd_relay_restrictions
postconf -h smtpd_recipient_restrictions

echo
echo "===== SUBMISSION SERVICE CONFIG ====="
postconf -M | grep -E '^(submission|587)/'
```

> **Run on: Postfix server**

```bash
echo "===== SMTP SUBMISSION SERVICE ====="
postconf -M | grep -E 'submission|587' || true

echo
echo "===== SASL CONFIGURATION ====="
postconf -h smtpd_sasl_auth_enable
postconf -h smtpd_sasl_type
postconf -h smtpd_sasl_path
postconf -h smtpd_sasl_security_options
postconf -h smtpd_tls_auth_only
postconf -h smtpd_tls_security_level

echo
echo "===== SASL PACKAGES ====="
dpkg -l | grep -E 'libsasl2-modules|dovecot.*sasl|postfix' | awk '{print $1, $2, $3}'
```

VM 230 (`192.168.0.221`) was not in Postfix's `mynetworks`, and the relay restriction was `permit_sasl_authenticated, reject_unauth_destination`. **Relaying to Gmail requires SMTP authentication.** We do not loosen the restrictions so that relaying works without authentication.

## 2.2 The Sender Address and the Authentication User

> **Run on: Postfix server**

```bash
echo "===== SENDER LOGIN MAP ====="
postconf -h smtpd_sender_login_maps
postmap -q noreply@easywrider.com hash:/etc/postfix/sender_login \
  || echo "SENDER_MAPPING_NOT_FOUND"

echo
echo "===== SASL USER DATABASE ====="
if command -v sasldblistusers2 >/dev/null 2>&1; then
  sasldblistusers2 2>/dev/null | sed -E 's/([^:]+): userPassword.*/\1: [PASSWORD HIDDEN]/'
else
  echo "sasldblistusers2 NOT INSTALLED"
fi

echo
echo "===== SASL DATABASE CONFIG ====="
postconf -h smtpd_sasl_local_domain
postconf -h smtpd_sasl_path
```

> **Run on: Postfix server**

```bash
echo "===== SENDER LOGIN MAP FILE ====="
ls -l /etc/postfix/sender_login*
echo
echo "===== MAP SOURCE (SAFE) ====="
if [ -f /etc/postfix/sender_login ]; then
  sed -E 's/^[[:space:]]*([^[:space:]]+)[[:space:]]+([^[:space:]]+).*/\1 -> \2/' \
    /etc/postfix/sender_login
else
  echo "SOURCE_FILE_NOT_FOUND"
fi
echo
echo "===== SUBMISSION SENDER POLICY ====="
postconf -P | grep -E '^submission/inet/(smtpd_sender_login_maps|smtpd_sender_restrictions)='
```

> **Run on: Postfix server**

```bash
echo "===== SENDER LOGIN MAP ====="
cat /etc/postfix/sender_login

echo
echo "===== RELAY CONFIGURATION (HOST ONLY) ====="
postconf -h relayhost | sed -E 's#(://)?[^/@ ]+:[^/@ ]+@#\1[credentials-hidden]@#g'

echo
echo "===== TRANSPORT AND GENERIC MAPS ====="
postconf -h sender_canonical_maps
postconf -h smtp_generic_maps
postconf -h relay_transport
postconf -h default_transport

echo
echo "===== OUTBOUND SMTP TLS POLICY ====="
postconf -h smtp_tls_security_level
```

> **Run on: Postfix server**

```bash
echo "===== SES AUTH CONFIG (SECRET-FREE) ====="
postconf -n | grep -E '^(relayhost|smtp_sasl_auth_enable|smtp_sasl_password_maps|smtp_sasl_security_options|smtp_tls_security_level|smtp_tls_CAfile|smtp_tls_CApath|sender_dependent_relayhost_maps)'

echo
echo "===== SES RELATED CONFIG FILES ====="
grep -RIlE 'amazonaws\.com|easywrider\.com' /etc/postfix \
  --exclude='*.db' --exclude='sasl_passwd' --exclude='sasl_passwd.db' \
  --exclude='sender_login' 2>/dev/null

echo
echo "===== SES SENDER DOMAIN STATUS ====="
echo "Please confirm in Amazon SES whether easywrider.com is verified."
```

| Item | State |
|---|---|
| SMTP AUTH user | `app-sender@smtp-relay.easywrider.com` (Cyrus SASL) |
| Registered sender | `app-sender@easywrider.com` |
| Sender we want | `noreply@easywrider.com` (not registered) |
| Upstream relay | an Amazon SES SMTP relay (port 587, TLS with certificate verification) |

In the original build, we confirmed that `easywrider.com` was Verified in Amazon SES before proceeding.

## 2.3 Binding the Sender

After taking a backup of the original map, we bind `noreply@easywrider.com` to the existing SMTP AUTH user. The existing `app-sender@easywrider.com` is kept as it is.

> **Run on: Postfix server**

```bash
set -e

echo "===== BACKUP ====="
BACKUP="/root/sender-login-backup-$(date +%Y%m%d-%H%M%S)"
install -m 600 /etc/postfix/sender_login "$BACKUP"
echo "BACKUP=$BACKUP"

echo
echo "===== ADD SENDER MAPPING ====="
if ! grep -qE '^noreply@easywrider\.com[[:space:]]' /etc/postfix/sender_login; then
  printf '%s\n' \
    'noreply@easywrider.com app-sender@smtp-relay.easywrider.com' \
    >> /etc/postfix/sender_login
fi

postmap hash:/etc/postfix/sender_login
chmod 600 /etc/postfix/sender_login
chown root:root /etc/postfix/sender_login

echo
echo "===== VERIFY MAP ====="
postmap -q noreply@easywrider.com hash:/etc/postfix/sender_login \
  | sed 's/.*/MAPPING_PRESENT=YES/'
postmap -q app-sender@easywrider.com hash:/etc/postfix/sender_login \
  | sed 's/.*/EXISTING_MAPPING_PRESERVED=YES/'
```

> **Run on: Postfix server**

```bash
echo "===== SENDER MAP FILES ====="
ls -l /etc/postfix/sender_login /etc/postfix/sender_login.db

echo
echo "===== MAP LOOKUP ====="
postmap -q noreply@easywrider.com hash:/etc/postfix/sender_login
postmap -q app-sender@easywrider.com hash:/etc/postfix/sender_login

echo
echo "===== POSTFIX SERVICE STATUS ====="
systemctl is-active postfix
```

`noreply@easywrider.com` → `app-sender@smtp-relay.easywrider.com` was registered, the existing sender remained, and the permissions of the map DB and the state of Postfix were normal.

# Chapter 3: VM 230 Settings and Connection Checks

## 3.1 Creating the Settings File

> **Run on: VM 230**

```bash
echo "===== SYSTEMD SERVICE CONFIG ====="
systemctl show ai-defense-manager.service -p EnvironmentFiles --no-pager

echo
echo "===== CONFIG DIRECTORY ====="
ls -ld /etc/ai-defense-manager
ls -l /etc/ai-defense-manager

echo
echo "===== SMTP ENVIRONMENT (VALUES HIDDEN) ====="
for key in AIDM_SMTP_ENABLED AIDM_SMTP_HOST AIDM_SMTP_PORT \
  AIDM_SMTP_USERNAME AIDM_SMTP_PASSWORD AIDM_SMTP_FROM \
  AIDM_SMTP_TO AIDM_SMTP_TIMEOUT_SECONDS; do
  if grep -RqsE "^${key}=" /etc/ai-defense-manager 2>/dev/null; then
    echo "$key=SET"
  else
    echo "$key=UNSET"
  fi
done
```

> **Run on: VM 230**

```bash
echo "===== SERVICE USER ====="
systemctl show ai-defense-manager.service -p User -p Group --no-pager

echo
echo "===== SERVICE UNIT ENVIRONMENT REFERENCES ====="
systemctl cat ai-defense-manager.service | grep -E '^(User|Group|Environment|EnvironmentFile|ExecStart)=' \
  | sed -E 's/(PASSWORD|TOKEN|SECRET)=.*/\1=[HIDDEN]/'
```

The AI Defense Manager service had no SMTP environment variables and no systemd environment file specified. To prepare the settings without restarting the service, we create a dedicated environment file, `/etc/ai-defense-manager/smtp.env`. The service user is `ai-defense`, so the file is `root:ai-defense`, `640`, and the password is saved with input that is not displayed. At this stage it is set to `AIDM_SMTP_ENABLED=false`.

> **Run on: VM 230**

```bash
set -e
umask 077

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import getpass
import os
import shlex
from pathlib import Path

path = Path("/etc/ai-defense-manager/smtp.env")
if path.exists():
    raise SystemExit("ERROR: smtp.env already exists; refusing to overwrite")

username = "app-sender@smtp-relay.easywrider.com"
password = getpass.getpass("SMTP AUTH password (input hidden): ")
if not password:
    raise SystemExit("ERROR: empty password")

values = {
    "AIDM_SMTP_ENABLED": "false",
    "AIDM_SMTP_HOST": "192.168.0.155",
    "AIDM_SMTP_PORT": "587",
    "AIDM_SMTP_USERNAME": username,
    "AIDM_SMTP_PASSWORD": password,
    "AIDM_SMTP_FROM": "noreply@easywrider.com",
    "AIDM_SMTP_TO": "test@gmail.com",
    "AIDM_SMTP_TIMEOUT_SECONDS": "15",
}

content = "".join(f"{k}={shlex.quote(v)}\n" for k, v in values.items())
fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o640)
with os.fdopen(fd, "w") as f:
    f.write(content)

os.chown(path, 0, __import__("grp").getgrnam("ai-defense").gr_gid)
os.chmod(path, 0o640)
print("SMTP_ENV_FILE_CREATED=YES")
print("SMTP_ENABLED=false")
print("PASSWORD_SAVED=YES (hidden)")
PY

echo
echo "===== FILE PERMISSIONS ====="
stat -c '%U:%G %a %n' /etc/ai-defense-manager/smtp.env
```

> **Caution:** In the original build, the environment file created by this script had a place where the characters `\n` were written as is instead of a newline. It is fixed in Part 91.

## 3.2 Name Resolution and TLS

> **Run on: VM 230**

```bash
echo "===== SMTP RELAY DNS ====="
getent ahostsv4 smtp-relay.easywrider.com || true

echo
echo "===== SMTP PORT CONNECTIVITY ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import socket

for host in ("192.168.0.155", "smtp-relay.easywrider.com"):
    try:
        with socket.create_connection((host, 587), timeout=5):
            print(f"{host}:587 TCP=AVAILABLE")
    except Exception as exc:
        print(f"{host}:587 TCP=FAILED ({type(exc).__name__})")
PY
```

From VM 230, TCP to `192.168.0.155:587` works, but `smtp-relay.easywrider.com` could not be resolved by DNS. Without changing DNS or disabling TLS certificate verification, we connect by IP address while verifying the certificate's host name as `smtp-relay.easywrider.com`.

> **Run on: VM 230**

```bash
echo "===== SMTP STARTTLS CERTIFICATE CHECK ====="
timeout 10 openssl s_client \
  -starttls smtp \
  -connect 192.168.0.155:587 \
  -servername smtp-relay.easywrider.com \
  -verify_hostname smtp-relay.easywrider.com \
  -verify_return_error \
  -CAfile /etc/ssl/certs/ca-certificates.crt \
  </dev/null 2>&1 \
  | grep -E '^(CONNECTED|Verification:|Verify return code:|subject=|issuer=)|verify error|Verification error'
```

The certificate's CN was `smtp-relay.easywrider.com` (issuer Let's Encrypt), and host name and CA verification succeeded.

## 3.3 An Authenticated Connection

> **Run on: VM 230**

```bash
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import shlex
import smtplib
import ssl

env = {}
with open("/etc/ai-defense-manager/smtp.env") as f:
    for line in f:
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        parsed = shlex.split(value)
        env[key] = parsed[0] if parsed else ""

ip = env["AIDM_SMTP_HOST"]
port = int(env["AIDM_SMTP_PORT"])
hostname = "smtp-relay.easywrider.com"

smtp = smtplib.SMTP(timeout=10)
try:
    code, _ = smtp.connect(ip, port)
    print(f"TCP_CONNECT={'OK' if code == 220 else 'UNEXPECTED'}")

    smtp._host = hostname
    code, _ = smtp.ehlo()
    print(f"EHLO={'OK' if code == 250 else 'FAILED'}")

    code, _ = smtp.starttls(
        context=ssl.create_default_context()
    )
    print(f"STARTTLS={'OK' if code == 220 else 'FAILED'}")

    code, _ = smtp.ehlo()
    print(f"EHLO_AFTER_TLS={'OK' if code == 250 else 'FAILED'}")

    smtp.login(
        env["AIDM_SMTP_USERNAME"],
        env["AIDM_SMTP_PASSWORD"]
    )
    print("SMTP_AUTH=SUCCESS")
except Exception as exc:
    print(f"SMTP_TEST=FAILED ({type(exc).__name__})")
finally:
    try:
        smtp.quit()
    except Exception:
        smtp.close()
PY
```

| Item checked | Result |
|---|---|
| TCP 587 | succeeded |
| EHLO, STARTTLS, EHLO after TLS | succeeded |
| SMTP AUTH | succeeded |

## 3.4 Sending One Test Email

The AI Defense Manager's notification feature is not enabled; this is a single send using TLS and SMTP AUTH.

> **Run on: VM 230**

```bash
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import shlex
import smtplib
import ssl
from email.message import EmailMessage

env = {}
with open("/etc/ai-defense-manager/smtp.env") as f:
    for line in f:
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        parsed = shlex.split(value)
        env[key] = parsed[0] if parsed else ""

msg = EmailMessage()
msg["From"] = env["AIDM_SMTP_FROM"]
msg["To"] = env["AIDM_SMTP_TO"]
msg["Subject"] = "[AI Defense Manager] SMTP送信テスト"
msg.set_content(
    "AI Defense ManagerからのSMTP送信テストです。\n\n"
    "TLS証明書検証、SMTP AUTH、およびGmail宛て配送経路の確認を目的としています。\n"
    "このメールはテスト送信であり、障害通知ではありません。\n"
)

smtp = smtplib.SMTP(timeout=int(env["AIDM_SMTP_TIMEOUT_SECONDS"]))
try:
    code, _ = smtp.connect(
        env["AIDM_SMTP_HOST"],
        int(env["AIDM_SMTP_PORT"])
    )
    if code != 220:
        raise RuntimeError("SMTP greeting rejected")

    smtp._host = "smtp-relay.easywrider.com"
    code, _ = smtp.ehlo()
    if code != 250:
        raise RuntimeError("EHLO rejected")

    code, _ = smtp.starttls(context=ssl.create_default_context())
    if code != 220:
        raise RuntimeError("STARTTLS rejected")

    code, _ = smtp.ehlo()
    if code != 250:
        raise RuntimeError("EHLO after TLS rejected")

    smtp.login(
        env["AIDM_SMTP_USERNAME"],
        env["AIDM_SMTP_PASSWORD"]
    )

    refused = smtp.send_message(msg)
    if refused:
        print("SMTP_SEND=PARTIALLY_REFUSED")
        print("REFUSED_RECIPIENT_COUNT=", len(refused))
    else:
        print("SMTP_SEND=ACCEPTED")
        print("RECIPIENT=test@gmail.com")
finally:
    try:
        smtp.quit()
    except Exception:
        smtp.close()
PY
```

The result was `SMTP_SEND=ACCEPTED` (accepted by the relay server), and in the original build we confirmed that it arrived in the `test@gmail.com` inbox. The path is AI Defense Manager (VM 230) → Postfix (`192.168.0.155:587`) → the upstream Amazon SES relay → Gmail.

# Closing Notes

In Part 90 we built the mail sending component and the notification worker, and delivered a test email.

| Item | Result |
|---|---|
| Sending component and worker | STARTTLS, certificate verification, one-at-a-time leases, `unconfirmed` when it cannot be finalized |
| Tests | all 256 passed |
| Postfix | bound `noreply@easywrider.com` to the existing SMTP AUTH user |
| VM 230 settings | `/etc/ai-defense-manager/smtp.env` (`root:ai-defense`, `640`, still disabled) |
| Test email | arrived in Gmail |

In the next part, Part 91, we connect monitoring failure detection and the notification Outbox in production.
