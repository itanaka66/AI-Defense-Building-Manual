# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 3: Running It Every 15 Seconds
# Section: 3.2 The Timer
# Run on: VM 220
# Script 2 of chapter 3 in this part

cat > /etc/systemd/system/wazuh-collector-metrics.timer <<'EOF'
[Unit]
Description=Periodic Wazuh Collector metrics update

[Timer]
OnBootSec=30s
OnUnitActiveSec=15s
AccuracySec=1s
Unit=wazuh-collector-metrics.service

[Install]
WantedBy=timers.target
EOF

systemd-analyze verify /etc/systemd/system/wazuh-collector-metrics.timer
echo "VERIFY_EXIT=$?"
