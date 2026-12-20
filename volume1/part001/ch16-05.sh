# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 16: Installing on LXC 109 (postgresql)
# Section: 16.4 Checking the Candidate Version
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 16 in this part

pct exec 109 -- bash -c '
set -e

apt-get update

echo "===== WAZUH AGENT CANDIDATE ====="
apt-cache policy wazuh-agent

echo "===== OS VERSION ====="
cat /etc/os-release | grep -E "^(PRETTY_NAME|VERSION_CODENAME)="
'
