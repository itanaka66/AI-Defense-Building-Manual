qm guest exec 220 -- bash -c '
echo "===== CHECK RULE ID COLLISIONS ====="
grep -RhnE "<rule[[:space:]]+id=\"10010[0-4]\"" \
  /var/ossec/etc/rules /var/ossec/ruleset/rules 2>/dev/null \
  || echo "PASS: IDs 100100-100104 are not in use"
'
