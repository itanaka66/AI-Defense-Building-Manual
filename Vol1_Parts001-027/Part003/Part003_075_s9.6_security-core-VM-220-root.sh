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
