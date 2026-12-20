# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 3: Checking Against Real Rules
# Section: 3.2 Creating One in an Isolated Network Namespace
# Run on: LXC401
# Script 2 of chapter 3 in this part

id && command -v unshare && command -v nft && unshare --version && nft --version && capsh --print | grep -E 'Current:|Bounding set'
