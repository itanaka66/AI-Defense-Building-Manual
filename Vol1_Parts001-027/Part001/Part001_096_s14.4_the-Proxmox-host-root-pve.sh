pct exec 103 -- bash -c '
echo "===== WAZUH REPOSITORY ====="
grep -R "packages.wazuh.com/4.x/apt" \
  /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null || true

echo "===== AGENT PACKAGE CANDIDATE ====="
apt-cache policy wazuh-agent | head -n 15
'
