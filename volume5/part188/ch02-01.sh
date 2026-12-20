# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 188 — Chapter 2: Reading the Set State as JSON
# Section: 2.1 Syntax of the Set Definition
# Run on: LXC401
# Script 1 of chapter 2 in this part

printf '%s\n' 'add set inet filter dynamic_block_v4 { type ipv4_addr; flags timeout; timeout 15m; }' | nft --check -f -
