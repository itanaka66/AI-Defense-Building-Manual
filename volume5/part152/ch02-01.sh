# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 152 — Chapter 2: Looking for Code That Operates a Firewall
# Section: 2.1 Searching the Code
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && grep -RInE 'nft|iptables|subprocess|firewall_state|temporary_block_ip' app --include='*.py'
