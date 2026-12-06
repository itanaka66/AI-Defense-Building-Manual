echo "===== TEST RULE 100104 ====="
grep -n -A 12 -B 3 '100104' \
  /var/ossec/etc/rules/local_rules.xml
