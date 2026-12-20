# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.5 Checking the Candidate Version
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 15 in this part

pct exec 105 -- bash -c '
set -e
apt-get update
echo
echo "===== WAZUH AGENT CANDIDATE ====="
apt-cache policy wazuh-agent
'
