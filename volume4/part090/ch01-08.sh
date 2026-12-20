# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 1: Building the Sending Component and the Worker
# Section: 1.4 Fixing How the Worker Handles Leases
# Run on: VM 230
# Script 8 of chapter 1 in this part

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
