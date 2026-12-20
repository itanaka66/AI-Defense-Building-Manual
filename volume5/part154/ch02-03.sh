# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 154 — Chapter 2: Checking a Set with Timeout
# Section: 2.2 Checking the Syntax
# Run on: LXC401
# Script 3 of chapter 2 in this part

printf '%s\n' 'add table inet nft_capability_test' 'add set inet nft_capability_test timeout_test { type ipv4_addr; flags timeout; timeout 15m; }' | nft -c -f -
