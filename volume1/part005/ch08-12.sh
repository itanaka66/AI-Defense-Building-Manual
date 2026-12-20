# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.6 Stopping the Automatic Restarts
# Run on: security-core VM 220 (root)
# Script 12 of chapter 8 in this part

systemctl stop wazuh-collector &&
systemctl is-active wazuh-collector
