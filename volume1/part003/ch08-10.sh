# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.6 Checking the Created File
# Run on: security-core VM 220 (root)
# Script 10 of chapter 8 in this part

echo "===== FILE STATUS ====="
stat -c '%U:%G %a %s bytes %n' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "===== LINE COUNT ====="
wc -l /usr/local/lib/wazuh-collector/collector.py

echo
echo "===== LAST 25 LINES ====="
tail -n 25 /usr/local/lib/wazuh-collector/collector.py

echo
echo "===== PYTHON SYNTAX CHECK ====="
python3 -m py_compile \
  /usr/local/lib/wazuh-collector/collector.py
