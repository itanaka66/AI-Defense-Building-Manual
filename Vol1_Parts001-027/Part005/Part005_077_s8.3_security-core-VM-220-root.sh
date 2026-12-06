install -o root -g root -m 755 \
  /tmp/wazuh-collector-hardening-test.py \
  /usr/local/lib/wazuh-collector/collector.py.candidate &&
python3 -m py_compile \
  /usr/local/lib/wazuh-collector/collector.py.candidate &&
stat -c '%n | %U:%G | %a | %s bytes' \
  /usr/local/lib/wazuh-collector/collector.py.candidate &&
sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /usr/local/lib/wazuh-collector/collector.py.candidate
