# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 9: Checking and Fixing the DB Insert
# Section: 9.6 Checking the Fix
# Run on: security-core VM 220 (root)
# Script 8 of chapter 9 in this part

echo "===== PYTHON SYNTAX ====="
python3 -m py_compile /usr/local/lib/wazuh-collector/collector.py
echo "SYNTAX: PASS"

echo
echo "===== SQL CONFLICT CLAUSE ====="
grep -n -A 5 -B 5 'ON CONFLICT\|%(mitre)s' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "===== process_line ====="
sed -n '290,315p' /usr/local/lib/wazuh-collector/collector.py

echo
echo "===== DIFF ====="
diff -u \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-duplicate-handling-20261118 \
  /usr/local/lib/wazuh-collector/collector.py
