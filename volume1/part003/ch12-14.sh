# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.6 Checking the State File and the Program
# Run on: security-core VM 220 (root)
# Script 14 of chapter 12 in this part

echo "===== COLLECTOR SOURCE METADATA ====="
stat -c 'Owner=%U Group=%G Mode=%a Size=%s Modified=%y' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "===== FUNCTION DEFINITIONS ====="
grep -nE '^def |^class ' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "===== SOURCE SYNTAX CHECK ====="
python3 -m py_compile \
  /usr/local/lib/wazuh-collector/collector.py \
  && echo "Python syntax: PASS"
