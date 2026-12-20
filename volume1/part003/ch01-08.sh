# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 1: Preparing the Target Database
# Section: 1.5 Setting the Password
# Run on: the Proxmox host (root@pve)
# Script 8 of chapter 1 in this part

pct exec 109 -- runuser -u postgres -- psql -X -d security_workbench
