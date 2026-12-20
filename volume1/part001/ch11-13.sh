# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.6 Setting the Manager Address
# Run on: the Proxmox host (root@pve)
# Script 13 of chapter 11 in this part

sed -i 's/<address>MANAGER_IP<\/address>/<address>192.168.0.220<\/address>/' \
  /var/ossec/etc/ossec.conf
