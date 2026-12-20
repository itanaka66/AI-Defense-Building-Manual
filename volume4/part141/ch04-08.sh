# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.1 The State of Production
# Run on: VM 230
# Script 8 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the event_sanitizer.py difference between production and the shadow
# Changes: none

diff -u /opt/ai-defense-manager/app/services/event_sanitizer.py /var/tmp/ai-defense-manager-shadow/app/services/event_sanitizer.py
