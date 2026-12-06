install -d \
  -o wazuh-collector \
  -g wazuh-collector \
  -m 700 \
  /var/lib/wazuh-collector

stat -c '%U:%G %a %n' /var/lib/wazuh-collector
