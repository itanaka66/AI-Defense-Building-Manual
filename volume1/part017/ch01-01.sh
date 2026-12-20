# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 1: Aligning File Permissions
# Run on: VM 230
# Script 1 of chapter 1 in this part

chown root:ai-defense \
  /opt/ai-defense-manager/app/api/wazuh.py \
  /opt/ai-defense-manager/app/schemas/wazuh.py \
  /opt/ai-defense-manager/app/services/wazuh_relay.py \
&& chmod 640 \
  /opt/ai-defense-manager/app/api/wazuh.py \
  /opt/ai-defense-manager/app/schemas/wazuh.py \
  /opt/ai-defense-manager/app/services/wazuh_relay.py \
&& stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager/app/api/wazuh.py \
  /opt/ai-defense-manager/app/schemas/wazuh.py \
  /opt/ai-defense-manager/app/services/wazuh_relay.py
