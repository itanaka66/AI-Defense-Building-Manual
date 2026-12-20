# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.4 Replacing the Production Code
# Run on: security-core VM 220 (root)
# Script 9 of chapter 8 in this part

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
