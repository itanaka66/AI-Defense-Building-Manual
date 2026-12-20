# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.1 Wazuh API Listening and Response
# Run on: security-core VM 220 (root)
# Script 1 of chapter 5 in this part

ss -lntp | grep -E ':(55000|1514|1515)\b'
