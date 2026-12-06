systemctl daemon-reload
systemctl enable --now wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer
systemctl is-enabled wazuh-platform-metrics.timer

echo "===== TIMER SCHEDULE ====="
systemctl list-timers wazuh-platform-metrics.timer --no-pager
