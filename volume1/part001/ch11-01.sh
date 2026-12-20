# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.1 Checking the Ports on the Manager Side
# Run on: security-core VM 220 (root)
# Script 1 of chapter 11 in this part

ss -lntup | grep -E ':1514|:1515'
