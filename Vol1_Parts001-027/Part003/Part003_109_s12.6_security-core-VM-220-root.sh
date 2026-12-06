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
