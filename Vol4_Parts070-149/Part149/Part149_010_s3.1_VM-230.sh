# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the route definitions of the Wazuh integration API
# Changes: none (source reading only)
grep -R -nE 'wazuh|alerts|OpenSearch' /opt/ai-defense-manager/app/api /opt/ai-defense-manager/app/services
