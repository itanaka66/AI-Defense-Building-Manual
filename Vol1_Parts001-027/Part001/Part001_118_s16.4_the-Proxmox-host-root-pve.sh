pct exec 109 -- bash -c '
set -e

apt-get update

echo "===== WAZUH AGENT CANDIDATE ====="
apt-cache policy wazuh-agent

echo "===== OS VERSION ====="
cat /etc/os-release | grep -E "^(PRETTY_NAME|VERSION_CODENAME)="
'
