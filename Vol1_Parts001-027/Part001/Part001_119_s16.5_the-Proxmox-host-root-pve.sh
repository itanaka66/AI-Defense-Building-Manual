pct exec 109 -- bash -c '
set -e
apt-get install -y wazuh-agent=4.14.10-1

echo "===== INSTALLED VERSION ====="
/var/ossec/bin/wazuh-agentd -V
'
