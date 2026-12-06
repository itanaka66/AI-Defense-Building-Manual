echo "===== VM220: COMPLETE LOCAL RULES STRUCTURE INVENTORY ====="

echo
echo "--- 1. Remaining rules file ---"
nl -ba /var/ossec/etc/rules/local_rules.xml | sed -n '40,140p'

echo
echo "--- 2. Rule IDs and group declarations ---"
grep -nE '<group|</group>|<rule |</rule>|<if_sid>|<if_matched_sid>|<description>' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 3. Duplicate rule IDs ---"
grep -oE '<rule[^>]*id="[0-9]+"' \
  /var/ossec/etc/rules/local_rules.xml \
  | sed -E 's/.*id="([0-9]+)"/\1/' \
  | sort | uniq -cd

echo
echo "--- 4. Known valid backup rule IDs ---"
grep -oE '<rule[^>]*id="[0-9]+"' \
  /var/ossec/etc/rules/local_rules.xml.backup-20261118-062100 \
  | sed -E 's/.*id="([0-9]+)"/\1/'

echo
echo "--- 5. File integrity metadata ---"
stat -c '%A %a %U:%G %s %n' \
  /var/ossec/etc/rules/local_rules.xml \
  /var/ossec/etc/rules/local_rules.xml.backup-20261118-062100

echo
echo "READ_ONLY_STRUCTURE_AUDIT=YES"
echo "RULE_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
