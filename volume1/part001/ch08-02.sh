# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 8: Checking Services and Listening Ports
# Section: 8.2 Checking the Listening Ports
# Run on: security-core VM 220 (root)
# Script 2 of chapter 8 in this part

ss -lntp | grep -E ':443|:9200|:55000'
