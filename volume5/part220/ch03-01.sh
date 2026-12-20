# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 220 — Chapter 3: Running for Real in an Isolated Environment
# Section: 3.1 Checking the Namespace
# Run on: LXC401
# Script 1 of chapter 3 in this part

ip netns list; printf '\n--- nft namespace capabilities ---\n'; capsh --print | grep -E 'Current:|Bounding set'
