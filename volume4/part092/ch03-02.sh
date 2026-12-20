# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 3: Running It in Production
# Section: 3.2 Enabling SMTP and Creating the Service and Timer
# Run on: VM 230
# Script 2 of chapter 3 in this part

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
