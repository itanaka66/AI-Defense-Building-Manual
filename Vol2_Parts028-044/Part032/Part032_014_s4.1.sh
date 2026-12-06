echo "===== EVENT EXTRACTION AND VALIDATION ====="
grep -n -A105 -B10 '^def extract_event' /usr/local/lib/wazuh-collector/collector.py
echo "===== INSERT AND DUPLICATE HANDLING ====="
grep -n -A28 -B5 '^INSERT_SQL\|^def process_line' /usr/local/lib/wazuh-collector/collector.py
