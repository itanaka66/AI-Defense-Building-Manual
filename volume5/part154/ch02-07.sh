# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 154 — Chapter 2: Checking a Set with Timeout
# Section: 2.4 Trying It with a Temporary Table
# Run on: LXC401
# Script 7 of chapter 2 in this part

nft add set inet nft_capability_test timeout_test '{ type ipv4_addr; flags timeout; timeout 15m; }'
