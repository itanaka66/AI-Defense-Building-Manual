# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 40 — Chapter 2: Checking the Script and Registering the Units
# Section: 2.4 Registering the Service and Timer While Disabled
# Run on: pve
# Script 4 of chapter 2 in this part

cat > /etc/systemd/system/pg-logical-backup.service <<'EOF'
[Unit]
Description=PostgreSQL logical backup from LXC 109 to TrueNAS
Wants=network-online.target
After=network-online.target mnt-pve-backup.mount
Requires=mnt-pve-backup.mount

[Service]
Type=oneshot
User=root
Group=root
UMask=0077
ExecStart=/usr/local/sbin/pg-logical-backup.sh
TimeoutStartSec=3h
EOF

cat > /etc/systemd/system/pg-logical-backup.timer <<'EOF'
[Unit]
Description=Daily PostgreSQL logical backup at 02:00 JST

[Timer]
OnCalendar=*-*-* 02:00:00
Persistent=false
Unit=pg-logical-backup.service

[Install]
WantedBy=timers.target
EOF

echo "===== SYSTEMD UNIT SYNTAX CHECK ====="
systemd-analyze verify \
  /etc/systemd/system/pg-logical-backup.service \
  /etc/systemd/system/pg-logical-backup.timer
echo "VERIFY_EXIT=$?"

echo
echo "===== SYSTEMD DAEMON RELOAD ====="
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo
echo "===== TIMER ENABLEMENT STATE ====="
systemctl is-enabled pg-logical-backup.timer 2>&1
echo "TIMER_ACTIVE_STATE:"
systemctl is-active pg-logical-backup.timer 2>&1
