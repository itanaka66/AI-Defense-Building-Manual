# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 5: Checking Wazuh → Ollama → AI Analysis
# Section: 5.3 Permissions of the Added Files
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 5 in this part

stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager/app/main.py \
  /opt/ai-defense-manager/app/core/config.py \
  /opt/ai-defense-manager/app/api/wazuh.py \
  /opt/ai-defense-manager/app/schemas/wazuh.py \
  /opt/ai-defense-manager/app/services/wazuh_relay.py \
  /etc/ai-defense-manager/credentials/relay-ca.crt \
  /etc/ai-defense-manager/credentials/relay-api.token
