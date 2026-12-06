qm guest exec 220 -- bash -c '
echo "===== SAME SOURCE IP RULE EXAMPLES ====="
grep -R -n -B 4 -A 8 "<same_source_ip" \
  /var/ossec/ruleset/rules \
  /var/ossec/etc/rules 2>/dev/null \
  | head -n 100

echo
echo "===== WAZUH LOGTEST AVAILABLE ====="
ls -l /var/ossec/bin/wazuh-logtest
'
