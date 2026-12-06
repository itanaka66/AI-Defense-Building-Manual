stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager/app/main.py \
  /opt/ai-defense-manager/app/core/config.py \
  /opt/ai-defense-manager/app/api/wazuh.py \
  /opt/ai-defense-manager/app/schemas/wazuh.py \
  /opt/ai-defense-manager/app/services/wazuh_relay.py \
  /etc/ai-defense-manager/credentials/relay-ca.crt \
  /etc/ai-defense-manager/credentials/relay-api.token
