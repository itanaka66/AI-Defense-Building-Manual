# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 2: Fixing the Search
# Section: 2.1 The Current Code
# Run on: VM 220
# Script 2 of chapter 2 in this part

find /var/ossec/logs/alerts -mindepth 1 -maxdepth 1 -type d -printf '%f\n'
