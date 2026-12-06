pct exec 105 -- bash -c '
set -e
apt-get update
echo
echo "===== WAZUH AGENT CANDIDATE ====="
apt-cache policy wazuh-agent
'
