install -d -o root -g root -m 700 /root/wazuh-collector-recovery

cp -a /usr/local/lib/wazuh-collector/collector.py \
  /root/wazuh-collector-recovery/collector.py.before-recovery

sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  /root/wazuh-collector-recovery/collector.py.before-recovery

stat -c '%n owner=%U:%G mode=%a size=%s' \
  /root/wazuh-collector-recovery/collector.py.before-recovery
