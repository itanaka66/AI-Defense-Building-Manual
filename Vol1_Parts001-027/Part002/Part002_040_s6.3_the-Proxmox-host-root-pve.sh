qm guest exec 220 -- bash -c '
echo "===== WAZUH CORRELATION RULE EXAMPLES ====="
grep -R -n -B 3 -A 8 \
  "frequency=.*timeframe=" \
  /var/ossec/ruleset/rules \
  --include="*.xml" | head -n 100
'
