# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 8: Checking Services and Listening Ports
# Section: 8.1 Checking That the Three Services Are Running
# Run on: security-core VM 220 (root)
# Script 1 of chapter 8 in this part

systemctl is-active wazuh-indexer
systemctl is-active wazuh-manager
systemctl is-active wazuh-dashboard
