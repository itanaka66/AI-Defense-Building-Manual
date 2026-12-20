# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 4: A Minimal API
# Section: 4.2 Starting and Checking
# Run on: VM 230 ai-defense-manager (root)
# Script 8 of chapter 4 in this part

find /opt/ai-defense-manager/app -maxdepth 2 -type f -printf '%M %u:%g %p\n'
