pct exec 109 -- bash -c '
echo "===== TEMPORARY SCRIPT: LINE COUNT ====="
wc -l /tmp/postgresql-wazuh-filter-ip.py

echo
echo "===== TEMPORARY SCRIPT: LAST 100 LINES ====="
tail -n 100 /tmp/postgresql-wazuh-filter-ip.py

echo
echo "===== PYTHON SYNTAX CHECK ====="
python3 -m py_compile /tmp/postgresql-wazuh-filter-ip.py
echo "EXIT CODE: $?"
'
