# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.4 Registering the Signing Key and Repository
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 15 in this part

pct exec 105 -- bash -c '
set -e

curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH \
  | gpg --dearmor -o /usr/share/keyrings/wazuh.gpg

chmod 644 /usr/share/keyrings/wazuh.gpg

echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  > /etc/apt/sources.list.d/wazuh.list

echo "Wazuh repository configured."
'
