# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 10: Running It as a systemd Service
# Section: 10.1 Preliminary Checks
# Run on: security-core VM 220 (root)
# Script 1 of chapter 10 in this part

echo "===== EXISTING UNIT ====="
systemctl status wazuh-collector.service --no-pager || true

echo
echo "===== UNIT FILE ====="
if [ -e /etc/systemd/system/wazuh-collector.service ]; then
    ls -l /etc/systemd/system/wazuh-collector.service
    cat /etc/systemd/system/wazuh-collector.service
else
    echo "No existing unit file"
fi

echo
echo "===== EXECUTION USER ====="
id wazuh-collector

echo
echo "===== SCRIPT PERMISSIONS ====="
stat -c '%U:%G %a %n' \
  /usr/local/lib/wazuh-collector/collector.py \
  /var/lib/wazuh-collector \
  /etc/wazuh-collector \
  /etc/wazuh-collector/.pgpass
