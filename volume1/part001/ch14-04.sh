# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.4 Checking the Repository Registration
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 14 in this part

pct exec 103 -- bash -c '
echo "===== WAZUH REPOSITORY ====="
grep -R "packages.wazuh.com/4.x/apt" \
  /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null || true

echo "===== AGENT PACKAGE CANDIDATE ====="
apt-cache policy wazuh-agent | head -n 15
'
