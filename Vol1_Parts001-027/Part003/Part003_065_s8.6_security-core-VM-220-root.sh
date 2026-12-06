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
