install -d \
  -o root \
  -g root \
  -m 755 \
  /usr/local/lib/wazuh-collector

stat -c '%U:%G %a %n' /usr/local/lib/wazuh-collector
