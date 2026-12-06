set -e

install -o root -g root -m 755 \
  /usr/local/lib/wazuh-collector/collector.py.candidate \
  /usr/local/lib/wazuh-collector/collector.py.new

cmp \
  /usr/local/lib/wazuh-collector/collector.py.candidate \
  /usr/local/lib/wazuh-collector/collector.py.new

mv -f \
  /usr/local/lib/wazuh-collector/collector.py.new \
  /usr/local/lib/wazuh-collector/collector.py

echo "=== FILE ==="
stat -c '%n | %U:%G | %a | %s bytes' \
  /usr/local/lib/wazuh-collector/collector.py

echo "=== SHA256 ==="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  /usr/local/lib/wazuh-collector/collector.py.backup-20261119
