# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.4 What Can Be Read Through the Wazuh API
# Run on: security-core VM 220 (root)
# Script 12 of chapter 5 in this part

ss -lntp | grep -E ':(9200|55000)\b'
