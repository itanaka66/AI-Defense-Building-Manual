# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.6 Setting the Manager Address
# Run on: the Proxmox host (root@pve)
# Script 11 of chapter 11 in this part

cp -a /var/ossec/etc/ossec.conf \
  /var/ossec/etc/ossec.conf.bak.$(date +%Y%m%d-%H%M%S)
