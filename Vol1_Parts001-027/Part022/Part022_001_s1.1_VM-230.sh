systemctl list-units --type=service --all --no-pager | grep -Ei 'wazuh|filebeat|ossec'
