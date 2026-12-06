systemctl is-active wazuh-collector.service
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState
