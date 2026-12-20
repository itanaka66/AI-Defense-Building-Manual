# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 154 — Chapter 2: Checking a Set with Timeout
# Section: 2.4 Trying It with a Temporary Table
# Run on: LXC401
# Script 9 of chapter 2 in this part

nft add element inet nft_capability_test timeout_test '{ 8.8.8.8 timeout 30s }' && nft -j list set inet nft_capability_test timeout_test
