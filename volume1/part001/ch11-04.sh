# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.3 Registering the Official Wazuh APT Repository
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 11 in this part

curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH \
  | gpg --no-default-keyring \
       --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg \
       --import

chmod 644 /usr/share/keyrings/wazuh.gpg
