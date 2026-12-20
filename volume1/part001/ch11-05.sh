# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.3 Registering the Official Wazuh APT Repository
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 11 in this part

echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  > /etc/apt/sources.list.d/wazuh.list
