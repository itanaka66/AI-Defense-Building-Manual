---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 92: Running the Notification Worker in Production"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 92 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 91 we made the 5-minute monitoring register into the notification Outbox. Here we check the notification worker and then run it in production.

1. Run the worker once by hand with SMTP still disabled
2. On a temporary DB, check the normal flow through the CLI, send failures and the Dead Letter, and lease expiry
3. Enable SMTP, and create the worker's systemd service and timer (every minute)
4. Actually send one failure email and one recovery email, confirm that they arrived, then start the timer

The existing 5-minute monitoring (Dependency Monitor) is not changed.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Running the Worker with SMTP Disabled

As the `ai-defense` user, with `/etc/ai-defense-manager/smtp.env` loaded only into the worker process, we run it just once. Since it is still `AIDM_SMTP_ENABLED=false`, no mail is sent and the Outbox is not updated.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP CONFIG FILE PERMISSION ====="
stat -c 'owner=%U group=%G mode=%a' /etc/ai-defense-manager/smtp.env
runuser -u ai-defense -- test -r /etc/ai-defense-manager/smtp.env \
  && echo "SMTP_ENV_READABLE=YES" \
  || { echo "SMTP_ENV_READABLE=NO"; exit 1; }

echo
echo "===== SMTP DISABLED WORKER TEST ====="
runuser -u ai-defense -- /bin/bash -c '
  set -a
  . /etc/ai-defense-manager/smtp.env
  set +a

  if [ "$AIDM_SMTP_ENABLED" != "false" ]; then
    echo "SAFETY_ABORT: SMTP is not disabled"
    exit 20
  fi

  exec /opt/ai-defense-manager/venv/bin/python \
    -m app.cli.notification_worker \
    --db-path /opt/ai-defense-manager/data/ai-defense.db \
    --limit 1
'
echo "WORKER_EXIT_CODE=$?"
```

The SMTP settings file could be read, SMTP was `false`, and the worker returned `disabled` with exit status `0`.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== WORKER CLI OPTIONS ====="
sed -n '1,220p' app/cli/notification_worker.py

echo
echo "===== WORKER SERVICE API ====="
sed -n '1,260p' app/services/notification_worker.py

echo
echo "===== OUTBOX TEST FILES ====="
find tests -maxdepth 1 -type f \
  \( -name '*notification*' -o -name '*outbox*' \) \
  -printf '%f\n' | sort

echo
echo "===== WORKER INTEGRATION TEST REFERENCES ====="
grep -R -n -E 'process_notifications|run_worker|send_notification|claim_due_notifications' \
  tests/test_notification* tests/test_outbox* 2>/dev/null | head -60
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== WORKER TESTS ====="
sed -n '1,240p' tests/test_notification_worker.py

echo
echo "===== OUTBOX INTEGRATION TESTS ====="
sed -n '1,260p' tests/test_notification_outbox_integration.py

echo
echo "===== OUTBOX API ====="
sed -n '1,300p' app/services/notification_outbox.py

echo
echo "===== CLI OPTIONS ====="
sed -n '1,180p' app/cli/notification_worker.py
```

When `smtp_enabled=False`, it returns `disabled` before opening the DB. When sending succeeds, it calls `mark_notification_sent()`; when it fails, `mark_notification_failed()`.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration \
  -v
```

The 15 tests for the worker, the Outbox and the link with failure detection passed.

# Chapter 2: Checking on a Temporary DB

## 2.1 The Normal Flow

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP ENV SAFETY ====="
if grep -Eq '^AIDM_SMTP_ENABLED=false$' /etc/ai-defense-manager/smtp.env; then
  echo "SMTP_DISABLED_IN_ENV=YES"
else
  echo "SMTP_DISABLED_IN_ENV=NO"
fi

echo
echo "===== WORKER FILE PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager/venv/bin/python \
  /opt/ai-defense-manager/app/cli/notification_worker.py \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== TEST RUNNER VERSION ====="
/opt/ai-defense-manager/venv/bin/python --version

echo
echo "===== WORKER UNIT/TIMER EXISTENCE ====="
systemctl list-unit-files --no-legend \
  'ai-defense-notification-worker*' 2>/dev/null || true
```

SMTP is disabled, the production DB is `ai-defense:ai-defense`, `600`, and the worker's systemd service and timer do not exist yet. We create a temporary DB under `/tmp`, replace the sending function with a test version, and run the CLI itself.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import json
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest.mock import patch

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
)
from app.services.notification_worker import run_notification_worker

with tempfile.TemporaryDirectory(prefix="aidm-worker-e2e-") as tmp:
    db = Path(tmp) / "e2e.db"
    initialize_notification_outbox(db)

    event_time = (
        datetime.now(timezone.utc) - timedelta(minutes=1)
    ).isoformat()

    with sqlite3.connect(db) as conn:
        inserted = enqueue_dependency_transition(
            conn,
            {"dependency": "ollama", "from": "up", "to": "down"},
            event_time,
        )
        print("EVENT_INSERTED:", inserted)
        print("EVENT_TIME_UTC:", event_time)

    with patch("app.services.notification_worker.settings") as cfg:
        cfg.smtp_enabled = True
        cfg.smtp_host = "mock.invalid"
        cfg.smtp_port = 587
        cfg.smtp_from = "test@example.invalid"
        cfg.smtp_to = "test@example.invalid"
        cfg.smtp_username = None
        cfg.smtp_password = None
        cfg.smtp_timeout_seconds = 1
        cfg.smtp_tls_server_name = None

        with patch(
            "app.services.notification_worker.send_notification"
        ) as mock_send:
            result = run_notification_worker(db, limit=1)
            print("WORKER_RESULT:", json.dumps(result, ensure_ascii=False))
            print("MOCK_SEND_CALLS:", mock_send.call_count)

    with sqlite3.connect(db) as conn:
        row = conn.execute("""
            SELECT status, attempts, lease_token, last_error
            FROM notification_outbox
        """).fetchone()
        print("OUTBOX_ROW:", row)
        print("INTEGRITY:", conn.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0])

    assert inserted is True
    assert result == {
        "status": "ok",
        "claimed": 1,
        "sent": 1,
        "failed": 0,
        "unconfirmed": 0,
    }
    assert mock_send.call_count == 1
    assert row == ("sent", 1, None, None)

print("E2E_RESULT: PASS")
PY
```

| Item checked | Result |
|---|---|
| Registering a failure event | succeeded |
| Worker pick-up | 1 |
| Calls to the sending function (replaced) | 1 |
| Outbox state | `sent` (`attempts` 1, `last_error` NULL) |
| Lease token | released |
| SQLite integrity | `ok` |

## 2.2 Send Failures and the Dead Letter

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest.mock import patch

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
)
from app.services.notification_worker import run_notification_worker

def now():
    return datetime.now(timezone.utc).isoformat()

with tempfile.TemporaryDirectory(prefix="aidm-worker-failure-") as tmp:
    db = Path(tmp) / "failure.db"
    initialize_notification_outbox(db)

    with sqlite3.connect(db) as conn:
        enqueue_dependency_transition(
            conn,
            {"dependency": "ollama", "from": "up", "to": "down"},
            (datetime.now(timezone.utc) - timedelta(minutes=2)).isoformat(),
        )

    with patch("app.services.notification_worker.settings") as cfg:
        cfg.smtp_enabled = True
        cfg.smtp_host = "mock.invalid"
        cfg.smtp_port = 587
        cfg.smtp_from = "test@example.invalid"
        cfg.smtp_to = "test@example.invalid"
        cfg.smtp_username = None
        cfg.smtp_password = None
        cfg.smtp_timeout_seconds = 1
        cfg.smtp_tls_server_name = None

        with patch(
            "app.services.notification_worker.send_notification",
            side_effect=RuntimeError("sensitive SMTP response"),
        ) as mock_send:
            for attempt in range(1, 6):
                result = run_notification_worker(db, limit=1)

                with sqlite3.connect(db) as conn:
                    row = conn.execute("""
                        SELECT status, attempts, lease_token, last_error
                        FROM notification_outbox
                    """).fetchone()

                print(
                    f"ATTEMPT_{attempt}:",
                    result,
                    "ROW=", row,
                )

                assert result["failed"] == 1
                assert row[1] == attempt
                assert row[2] is None
                assert row[3] == "smtp_runtimeerror"
                assert "sensitive" not in row[3]

                if attempt < 5:
                    assert row[0] == "pending"
                    # Advance the time only in the temporary DB so the next retry is possible
                    with sqlite3.connect(db) as conn:
                        conn.execute("""
                            UPDATE notification_outbox
                            SET available_at = ?
                        """, (
                            (datetime.now(timezone.utc)
                             - timedelta(seconds=1)).isoformat(),
                        ))
                else:
                    assert row[0] == "dead_letter"

            print("MOCK_SEND_CALLS:", mock_send.call_count)
            assert mock_send.call_count == 5

    with sqlite3.connect(db) as conn:
        print("INTEGRITY:", conn.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0])

print("FAILURE_E2E_RESULT: PASS")
PY
```

| Attempt | Result | Outbox state |
|---:|---|---|
| 1–4 | failed | `pending` |
| 5 | failed | `dead_letter` |

With `attempts=5`, the lease token was released each time, and the only error recorded was `smtp_runtimeerror`. Secrets such as the body of the SMTP response are not recorded.

## 2.3 Lease Expiry

Assuming the worker stopped partway through processing, we check whether another worker can re-claim the event after the lease expires.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
    claim_due_notifications,
    mark_notification_sent,
)

def ts(delta=0):
    return (
        datetime.now(timezone.utc) + timedelta(seconds=delta)
    ).isoformat()

with tempfile.TemporaryDirectory(prefix="aidm-lease-e2e-") as tmp:
    db = Path(tmp) / "lease.db"
    initialize_notification_outbox(db)

    with sqlite3.connect(db) as conn:
        enqueue_dependency_transition(
            conn,
            {"dependency": "ollama", "from": "up", "to": "down"},
            ts(-120),
        )

    # Worker A claims the event
    first = claim_due_notifications(
        db, ts(), limit=1, lease_seconds=2
    )
    assert len(first) == 1
    token_a = first[0]["lease_token"]
    print("WORKER_A_CLAIMED:", first[0]["id"])
    print("WORKER_A_TOKEN_PRESENT:", bool(token_a))

    # Worker B cannot claim it before the lease expires
    before_expiry = claim_due_notifications(
        db, ts(1), limit=1, lease_seconds=2
    )
    print("BEFORE_EXPIRY_RECLAIM:", len(before_expiry))
    assert before_expiry == []

    # Advance the time to reproduce lease expiry
    reclaimed = claim_due_notifications(
        db, ts(3), limit=1, lease_seconds=120
    )
    assert len(reclaimed) == 1
    token_b = reclaimed[0]["lease_token"]
    print("WORKER_B_RECLAIMED:", reclaimed[0]["id"])
    print("TOKEN_CHANGED:", token_a != token_b)
    assert token_a != token_b

    # The old Worker A cannot update it
    stale_update = mark_notification_sent(
        db, reclaimed[0]["id"], token_a, ts()
    )
    print("STALE_WORKER_UPDATE:", stale_update)
    assert stale_update is False

    # The new Worker B can finalize it normally
    valid_update = mark_notification_sent(
        db, reclaimed[0]["id"], token_b, ts()
    )
    print("CURRENT_WORKER_UPDATE:", valid_update)
    assert valid_update is True

    with sqlite3.connect(db) as conn:
        row = conn.execute("""
            SELECT status, attempts, lease_token, sent_at
            FROM notification_outbox
        """).fetchone()
        print("FINAL_ROW:", row)
        print("INTEGRITY:", conn.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0])

    assert row[0] == "sent"
    assert row[1] == 2
    assert row[2] is None
    assert row[3] is not None

print("LEASE_E2E_RESULT: PASS")
PY
```

| Item checked | Result |
|---|---|
| Pick-up by worker A | succeeded |
| Re-claim by worker B before expiry | rejected |
| Re-claim by worker B after expiry | succeeded (the token changes) |
| "Sent" update with the old token | `False` (rejected) |
| "Sent" update with the new token | `True` |
| Final state | `sent`, `attempts=2` |

## 2.4 Checking Production and the Full Test Suite

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP ENABLE FLAG ====="
grep -E '^AIDM_SMTP_ENABLED=' /etc/ai-defense-manager/smtp.env \
  | sed 's/=.*/=<value hidden>/'

echo
echo "===== NOTIFICATION WORKER UNITS ====="
for unit in \
  ai-defense-notification-worker.service \
  ai-defense-notification-worker.timer
do
  if systemctl list-unit-files --no-legend "$unit" 2>/dev/null \
      | grep -q "$unit"; then
    systemctl is-enabled "$unit" 2>/dev/null || true
    systemctl is-active "$unit" 2>/dev/null || true
  else
    echo "$unit: NOT_INSTALLED"
  fi
done

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl is-enabled ai-defense-dependency-monitor.timer
systemctl is-active ai-defense-dependency-monitor.timer
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart --no-pager

echo
echo "===== PRODUCTION DATABASE READ-ONLY CHECK ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = f"file:{db}?mode=ro"

with sqlite3.connect(uri, uri=True) as conn:
    print("DB_EXISTS:", db.is_file())
    print("DB_SIZE_BYTES:", db.stat().st_size)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])

    tables = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    print("TABLE_notification_outbox:",
          "PRESENT" if "notification_outbox" in tables else "ABSENT")

    if "notification_outbox" in tables:
        rows = conn.execute("""
            SELECT status, COUNT(*)
            FROM notification_outbox
            GROUP BY status
            ORDER BY status
        """).fetchall()
        print("OUTBOX_STATUS_COUNTS:", rows)
PY
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP ENABLED VALUE ====="
 /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

env = Path("/etc/ai-defense-manager/smtp.env")
value = None
for line in env.read_text().splitlines():
    if line.startswith("AIDM_SMTP_ENABLED="):
        value = line.split("=", 1)[1].strip().lower()
        break

print("SMTP_ENABLED:", value if value in ("true", "false") else "UNSET_OR_INVALID")
PY

echo
echo "===== FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v 2>&1
TEST_RC=${PIPESTATUS[0]}
echo
echo "FULL_TEST_EXIT_CODE=$TEST_RC"
exit "$TEST_RC"
```

The worker's service and timer did not exist yet, the monitoring timer was `enabled / active`, the Outbox table existed with 0 rows, and SQLite integrity was `ok`. All 258 tests passed.

# Chapter 3: Running It in Production

## 3.1 Final Checks

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP CONFIGURATION (SAFE) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
p = Path("/etc/ai-defense-manager/smtp.env")
keys = (
    "AIDM_SMTP_ENABLED",
    "AIDM_SMTP_HOST",
    "AIDM_SMTP_PORT",
    "AIDM_SMTP_USERNAME",
    "AIDM_SMTP_FROM",
    "AIDM_SMTP_TO",
    "AIDM_SMTP_TIMEOUT_SECONDS",
    "AIDM_SMTP_TLS_SERVER_NAME",
)
values = {}
for line in p.read_text().splitlines():
    if "=" in line and not line.lstrip().startswith("#"):
        k, v = line.split("=", 1)
        values[k.strip()] = v.strip()

for key in keys:
    value = values.get(key, "<unset>")
    if key == "AIDM_SMTP_USERNAME" and value != "<unset>":
        value = "<configured>"
    print(f"{key}={value}")

print("PASSWORD_PRESENT:", bool(values.get("AIDM_SMTP_PASSWORD")))
print("ENV_FILE_MODE:", oct(p.stat().st_mode & 0o777))
print("ENV_FILE_OWNER_UID:", p.stat().st_uid)
print("ENV_FILE_OWNER_GID:", p.stat().st_gid)
PY

echo
echo "===== WORKER CLI HELP ====="
/opt/ai-defense-manager/venv/bin/python -m app.cli.notification_worker --help

echo
echo "===== EXISTING SYSTEMD UNITS ====="
systemctl cat ai-defense-dependency-monitor.service
systemctl cat ai-defense-dependency-monitor.timer

echo
echo "===== WORKER FILES ====="
ls -l app/cli/notification_worker.py app/services/notification_worker.py
namei -l /etc/ai-defense-manager/smtp.env
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== WORKER UNIT COLLISIONS ====="
for unit in ai-defense-notification-worker.service ai-defense-notification-worker.timer; do
    if systemctl list-unit-files --no-legend "$unit" | grep -q "$unit"; then
        echo "$unit: EXISTS"
    else
        echo "$unit: ABSENT"
    fi
done
```

The SMTP credentials are set, and the `ai-defense` user can read the environment file.

## 3.2 Enabling SMTP and Creating the Service and Timer

We enable SMTP and create a dedicated systemd service (oneshot) and timer (every minute). So that notifications that had accumulated before the test are not sent unexpectedly, **the timer is only registered and enabled, and not started yet**.

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="/root/aidm-notification-activation-${STAMP}"
mkdir -m 700 "$BACKUP"

echo "===== BACKUP SMTP CONFIG ====="
cp -a /etc/ai-defense-manager/smtp.env "$BACKUP/smtp.env"

echo "===== ENABLE SMTP ====="
sed -i 's/^AIDM_SMTP_ENABLED=.*/AIDM_SMTP_ENABLED=true/' \
  /etc/ai-defense-manager/smtp.env
grep '^AIDM_SMTP_ENABLED=' /etc/ai-defense-manager/smtp.env

echo "===== CREATE WORKER SERVICE ====="
cat > /etc/systemd/system/ai-defense-notification-worker.service <<'EOF'
[Unit]
Description=AI Defense Notification Outbox Worker
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
User=ai-defense
Group=ai-defense
WorkingDirectory=/opt/ai-defense-manager
EnvironmentFile=/etc/ai-defense-manager/smtp.env
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.notification_worker --db-path /opt/ai-defense-manager/data/ai-defense.db --limit 10
TimeoutStartSec=120s
UMask=0077

NoNewPrivileges=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectSystem=strict
ProtectHome=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
RestrictSUIDSGID=yes
CapabilityBoundingSet=
ReadWritePaths=/opt/ai-defense-manager/data
EOF

echo "===== CREATE WORKER TIMER ====="
cat > /etc/systemd/system/ai-defense-notification-worker.timer <<'EOF'
[Unit]
Description=Run AI Defense Notification Worker Every Minute

[Timer]
OnBootSec=2min
OnUnitActiveSec=1min
AccuracySec=15s
Unit=ai-defense-notification-worker.service

[Install]
WantedBy=timers.target
EOF

echo "===== SYSTEMD RELOAD AND VERIFY ====="
systemctl daemon-reload
systemd-analyze verify \
  /etc/systemd/system/ai-defense-notification-worker.service \
  /etc/systemd/system/ai-defense-notification-worker.timer

echo "===== ENABLE TIMER WITHOUT STARTING ====="
systemctl enable ai-defense-notification-worker.timer

echo "===== CURRENT OUTBOX PREFLIGHT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status
        ORDER BY status
    """).fetchall()
    print("OUTBOX_STATUS_COUNTS:", rows)
    print("PENDING_OR_SENDING:",
          sum(count for status, count in rows
              if status in ("pending", "sending")))
PY

echo "===== TIMER STATE (MUST NOT BE ACTIVE YET) ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer || true

echo "===== UNIT STATUS ====="
systemctl show ai-defense-notification-worker.service \
  -p User -p Group -p EnvironmentFiles -p ExecStart --no-pager

echo "BACKUP_DIR=$BACKUP"
echo "CONFIGURATION_STAGE: COMPLETE"
```

SMTP is enabled, the worker service is registered, and the timer is `enabled / inactive`. There were 0 events waiting to be sent.

## 3.3 Sending a Failure Email

We register just one test "Ollama failure" event in the production Outbox and run the worker once through systemd. The recipient is the configured `test@gmail.com`.

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== INSERT ONE TEST INCIDENT EVENT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from datetime import datetime, timezone
from app.services.notification_outbox import enqueue_dependency_transition

db = "/opt/ai-defense-manager/data/ai-defense.db"
occurred_at = datetime.now(timezone.utc).isoformat()

with sqlite3.connect(db) as conn:
    enqueue_dependency_transition(
        conn,
        {"dependency": "ollama", "from": "up", "to": "down"},
        occurred_at,
    )

with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, event_type, dependency, status, attempts
        FROM notification_outbox
        WHERE occurred_at = ?
    """, (occurred_at,)).fetchall()
    print("INSERTED_TEST_EVENTS:", rows)
    assert len(rows) == 1
    assert rows[0][3] == "pending"
PY

echo
echo "===== RUN ONE-SHOT WORKER VIA SYSTEMD ====="
systemctl start ai-defense-notification-worker.service

echo
echo "===== WORKER RESULT ====="
systemctl show ai-defense-notification-worker.service \
  -p Result -p ExecMainStatus -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-notification-worker.service \
  --since "2 minutes ago" --no-pager -o cat

echo
echo "===== OUTBOX FINAL STATE ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, status, attempts, lease_token, sent_at, last_error
        FROM notification_outbox
        ORDER BY id DESC LIMIT 3
    """).fetchall()
    for row in rows:
        print("OUTBOX_ROW:", row)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY

echo
echo "===== TIMER STILL NOT RUNNING ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer || true
```

The worker reported `success`, picked up and sent 1, the Outbox became `sent`, the lease token was released, and SQLite integrity was `ok`. In the original build, we confirmed that an email with the subject `[AI Defense Manager] 障害発生: ollama` (failure: ollama) arrived and that its body stated `up → down` for `ollama`.

## 3.4 Sending a Recovery Email

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== INSERT RECOVERY TEST EVENT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from datetime import datetime, timezone
from app.services.notification_outbox import enqueue_dependency_transition

db = "/opt/ai-defense-manager/data/ai-defense.db"
occurred_at = datetime.now(timezone.utc).isoformat()

with sqlite3.connect(db) as conn:
    enqueue_dependency_transition(
        conn,
        {"dependency": "ollama", "from": "down", "to": "up"},
        occurred_at,
    )

with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, event_type, dependency, status, attempts
        FROM notification_outbox
        WHERE occurred_at = ?
    """, (occurred_at,)).fetchall()
    print("INSERTED_RECOVERY_EVENTS:", rows)
    assert len(rows) == 1 and rows[0][3] == "pending"
PY

echo
echo "===== RUN WORKER ONCE ====="
systemctl start ai-defense-notification-worker.service

echo
echo "===== WORKER RESULT ====="
systemctl show ai-defense-notification-worker.service \
  -p Result -p ExecMainStatus -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-notification-worker.service \
  --since "2 minutes ago" --no-pager -o cat

echo
echo "===== OUTBOX STATE ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, event_type, dependency, status, attempts,
               lease_token, sent_at, last_error
        FROM notification_outbox
        ORDER BY id DESC LIMIT 3
    """).fetchall()
    for row in rows:
        print("OUTBOX_ROW:", row)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY

echo
echo "===== TIMER STATE ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer || true
```

| Item | Failure notification | Recovery notification |
|---|---|---|
| Event | `up → down` | `down → up` |
| Outbox ID | 1 | 2 |
| SMTP sending | succeeded | succeeded |
| Attempts | 1 | 1 |
| Final state | `sent` | `sent` |

In the original build, we confirmed that the recovery email arrived as well.

## 3.5 Starting the Timer

> **Run on: VM 230**

```bash
set -euo pipefail

echo "===== START NOTIFICATION WORKER TIMER ====="
systemctl start ai-defense-notification-worker.timer

echo
echo "===== ENABLED / ACTIVE ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer

echo
echo "===== TIMER SCHEDULE ====="
systemctl list-timers --all ai-defense-notification-worker.timer --no-pager

echo
echo "===== WORKER UNIT STATUS ====="
systemctl status ai-defense-notification-worker.service --no-pager -l | head -25

echo
echo "===== DEPENDENCY MONITOR PRESERVED ====="
systemctl is-enabled ai-defense-dependency-monitor.timer
systemctl is-active ai-defense-dependency-monitor.timer

echo
echo "===== OUTBOX STATUS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status ORDER BY status
    """).fetchall()
    print("OUTBOX_STATUS_COUNTS:", rows)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY
```

> **Run on: VM 230**

```bash
echo "===== WORKER SERVICE RESULT ====="
systemctl show ai-defense-notification-worker.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp --no-pager

echo
echo "===== RECENT WORKER LOG ====="
journalctl -u ai-defense-notification-worker.service \
  -n 20 --no-pager -o short-iso

echo
echo "===== TIMER STATUS ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer
systemctl list-timers ai-defense-notification-worker.timer --no-pager

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl is-active ai-defense-dependency-monitor.timer

echo
echo "===== OUTBOX STATUS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    print("OUTBOX_STATUS_COUNTS:", conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status ORDER BY status
    """).fetchall())
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY
```

When checked, the worker was still `activating` (the oneshot service was processing), so we checked the result after it finished. The result of the first scheduled run was as follows, because there was nothing to send.

```text
{"status":"ok","claimed":0,"sent":0,"failed":0,"unconfirmed":0}
```

| Item | State |
|---|---|
| SMTP | enabled |
| Worker service | ended normally (exit status `0`) |
| Worker timer | `enabled / active`, every minute |
| Events waiting to be sent | 0 |
| Events sent | 2 |
| Monitoring timer | `active` |

# Closing Notes

In Part 92 we ran the notification worker in production.

| Part | Behavior |
|---|---|
| Monitoring (Dependency Monitor) | monitors the services it depends on every 5 minutes |
| Outbox | keeps failure and recovery events |
| Notification worker | processes unsent events every minute |
| SMTP | sends to the upstream relay through Postfix |
| On failure | retries, up to 5 times, then the Dead Letter |
| Leases | re-claimed if a worker stops; updates from an old worker are rejected |

In the next part, Part 93, as an operational check we examine the notification worker and the Outbox, and create backups of the AI Defense Manager DB.
