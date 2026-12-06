echo "===== MONITORING SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'wazuh|prometheus|victoria|grafana|node.exporter|zabbix|monitor' || true

echo "===== SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager

echo "===== COLLECTOR SERVICE CONFIG ====="
systemctl show wazuh-collector.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts \
  -p Restart -p RestartUSec -p StartLimitBurst -p StartLimitIntervalUSec
