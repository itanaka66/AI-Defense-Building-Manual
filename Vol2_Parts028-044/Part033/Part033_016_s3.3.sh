systemctl daemon-reload
systemctl enable --now wazuh-collector-metrics.timer
echo "ENABLE_EXIT=$?"
echo "===== TIMER STATUS ====="
systemctl status wazuh-collector-metrics.timer --no-pager -l
echo "===== NEXT ACTIVATION ====="
systemctl list-timers wazuh-collector-metrics.timer --no-pager
