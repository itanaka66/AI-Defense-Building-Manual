systemctl is-active wazuh-collector &&
systemctl show wazuh-collector \
  -p MainPID -p NRestarts -p ActiveEnterTimestamp &&
sha256sum /usr/local/lib/wazuh-collector/collector.py &&
stat -c '%U:%G %a %s %y' \
  /var/lib/wazuh-collector/state.json
