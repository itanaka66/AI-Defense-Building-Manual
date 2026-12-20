# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 2: Checking the Service Environment
# Run on: VM 230
# Script 5 of chapter 2 in this part

stat -c '%n | modified=%y | mtime_epoch=%Y' app/core/config.py app/services/firewall_authorization_transport.py
