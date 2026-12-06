echo "===== PARENT RULE 100100 ====="
grep -n -A 15 -B 5 'id="100100"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== POSTGRESQL DECODER ====="
grep -R -n -A 12 -B 3 \
  'POSTGRESQL_WARNING\|POSTGRESQL_' \
  /var/ossec/etc/decoders /var/ossec/etc/rules
