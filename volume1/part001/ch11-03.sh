# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.3 Registering the Official Wazuh APT Repository
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 11 in this part

apt-get update
apt-get install -y curl gnupg apt-transport-https
