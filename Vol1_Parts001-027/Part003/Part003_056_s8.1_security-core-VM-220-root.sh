install -d \
  -o wazuh-collector \
  -g wazuh-collector \
  -m 700 \
  /etc/wazuh-collector

stat -c '%U:%G %a %n' /etc/wazuh-collector
