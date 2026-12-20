# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 1: Why the Analysis Fails
# Section: 1.2 Log and Connection Target
# Run on: ai-defense-manager VM 230 (root)
# Script 6 of chapter 1 in this part

curl -sS --connect-timeout 5 --max-time 10 http://192.168.0.180:11434/api/tags
