pct exec 109 -- bash -c '
echo "===== SCRIPT LINE COUNT ====="
wc -l /usr/local/sbin/postgresql-wazuh-filter.py

echo "===== SCRIPT END ====="
tail -n 50 /usr/local/sbin/postgresql-wazuh-filter.py

echo "===== MAIN FUNCTION CHECK ====="
grep -nE "^def main|^if __name__|output.write|source.readline|source.seek" \
  /usr/local/sbin/postgresql-wazuh-filter.py || true
'
