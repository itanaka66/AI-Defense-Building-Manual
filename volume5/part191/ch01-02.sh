# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 1: Checking the Specification
# Run on: LXC401
# Script 2 of chapter 1 in this part

dpkg -L libnftables1 nftables | grep -Ei 'json|schema|include|nftables\.h|\.so$|\.json$'
