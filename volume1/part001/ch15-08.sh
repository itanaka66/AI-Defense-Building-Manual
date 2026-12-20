# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.7 Setting the Manager Address
# Run on: the Proxmox host (root@pve)
# Script 8 of chapter 15 in this part

pct exec 105 -- bash -c '
set -e

cp /var/ossec/etc/ossec.conf \
   /var/ossec/etc/ossec.conf.backup-before-manager

sed -i \
  "s|<address>MANAGER_IP</address>|<address>192.168.0.220</address>|" \
  /var/ossec/etc/ossec.conf

echo "===== MANAGER CONFIG ====="
grep -A5 -B2 "<server>" /var/ossec/etc/ossec.conf
'
