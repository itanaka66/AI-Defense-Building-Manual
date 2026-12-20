# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 2: Why the Collector Could Not Read After the Switch
# Section: 2.3 The Process That Creates the Files
# Run on: VM 220
# Script 7 of chapter 2 in this part

stat -c '%n | mode=%a (%A) | owner=%U:%G | inode=%i' /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json /var/ossec/logs/alerts/alerts.json
