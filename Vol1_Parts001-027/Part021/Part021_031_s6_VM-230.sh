journalctl -u ssh.service --since "24 hours ago" --no-pager | grep -Ei 'Accepted|Failed|Invalid user|authentication failure|Connection closed|Disconnected|maximum authentication attempts'
