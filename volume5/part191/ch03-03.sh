# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 3: Checking Against Real Rules
# Section: 3.2 Creating One in an Isolated Network Namespace
# Run on: LXC401
# Script 3 of chapter 3 in this part

unshare -n -- sh -c 'set -eu; nft add table inet filter; nft add set inet filter dynamic_block_v4 "{ type ipv4_addr; flags timeout; }"; nft add chain inet filter input "{ type filter hook input priority 0; policy accept; }"; nft add rule inet filter input ip saddr @dynamic_block_v4 drop; nft -j list chain inet filter input'
