systemctl show wazuh-collector.service \
  -p Restart \
  -p RestartUSec \
  -p NRestarts \
  -p ActiveState \
  -p SubState
