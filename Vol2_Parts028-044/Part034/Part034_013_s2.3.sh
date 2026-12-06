echo "===== SERVICE UNIT ====="
cat /etc/systemd/system/wazuh-platform-metrics.service

echo "===== TIMER UNIT ====="
cat /etc/systemd/system/wazuh-platform-metrics.timer

echo "===== TIMER UNIT VALIDATION ====="
systemd-analyze verify /etc/systemd/system/wazuh-platform-metrics.timer
echo "TIMER_VERIFY_EXIT=$?"
