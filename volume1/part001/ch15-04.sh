# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.3 Checks Before Installation
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 15 in this part

pct exec 105 -- bash -c '
echo "===== REQUIRED COMMANDS ====="
command -v curl || true
command -v gpg || true

echo "===== EXISTING WAZUH AGENT ====="
if dpkg -l wazuh-agent 2>/dev/null | grep "^ii"; then
    echo "Wazuh Agent already installed"
else
    echo "Wazuh Agent not installed"
fi

echo "===== OS ====="
cat /etc/os-release | grep -E "^(PRETTY_NAME|VERSION_CODENAME)="
'
