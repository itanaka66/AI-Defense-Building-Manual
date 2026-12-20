# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.4 Backup
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager && cp -a app/services/wazuh_relay.py /root/wazuh-relay-backup-20261121.py && cp -a app/services/ai_analysis.py /root/ai-analysis-backup-privacy-20261121.py && sha256sum app/services/wazuh_relay.py /root/wazuh-relay-backup-20261121.py app/services/ai_analysis.py /root/ai-analysis-backup-privacy-20261121.py
