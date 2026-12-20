# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 3: Backing Up LXC 109
# Run on: pve
# Script 1 of chapter 3 in this part

vzdump 109 --storage local --mode snapshot --compress zstd --remove 0
