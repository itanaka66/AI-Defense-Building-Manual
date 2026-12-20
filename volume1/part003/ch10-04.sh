# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 10: Running It as a systemd Service
# Section: 10.2 Creating the Service Definition
# Run on: security-core VM 220 (root)
# Script 4 of chapter 10 in this part

sed -i '/^Documentation=local$/d' \
  /etc/systemd/system/wazuh-collector.service

echo "===== UPDATED UNIT ====="
cat -n /etc/systemd/system/wazuh-collector.service

echo
echo "===== SYSTEMD VERIFY ====="
systemd-analyze verify /etc/systemd/system/wazuh-collector.service

echo
echo "===== VERIFY EXIT CODE ====="
echo $?
