# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 4: Creating VM 220 (Security Core)
# Section: 4.3 Confirming That the VMIDs Are Unused
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 4 in this part

qm list | grep -E '(^|[[:space:]])(220|221)([[:space:]]|$)'
pct list | grep -E '(^|[[:space:]])(220|221)([[:space:]]|$)'
