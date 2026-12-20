# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 2: The Relay Side
# Section: 2.4 Listening
# Run on: VM 220
# Script 4 of chapter 2 in this part

ss -lntp | grep -E '(:8765|:9200)\b'
