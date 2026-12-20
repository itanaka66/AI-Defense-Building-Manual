# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.10 Checking the Diff and Applying
# Run on: ai-defense-manager VM 230 (root)
# Script 18 of chapter 3 in this part

cd /opt/ai-defense-manager && diff -u /root/wazuh-relay-backup-20261121.py app/services/wazuh_relay.py; diff -u /root/ai-analysis-backup-privacy-20261121.py app/services/ai_analysis.py
