# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.5 Testing the Correlation Rule
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 8 in this part

qm guest exec 220 -- /var/ossec/bin/wazuh-analysisd -t
