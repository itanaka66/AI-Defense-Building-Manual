qm guest exec 220 -- bash -c '
echo "===== RULE BACKUPS ====="
ls -lht /var/ossec/etc/rules/local_rules.xml.backup* 2>/dev/null | head -n 10

echo
echo "===== CURRENT RULE FILE ====="
stat -c "%U:%G %a %s bytes %y %n" \
  /var/ossec/etc/rules/local_rules.xml
'
