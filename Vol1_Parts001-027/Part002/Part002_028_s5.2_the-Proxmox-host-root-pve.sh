qm guest exec 220 -- bash -c '
echo "===== WAZUH MANAGER STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== LOCAL RULE FILE ====="
ls -lh /var/ossec/etc/rules/local_rules.xml

echo
echo "===== EXISTING LOCAL RULES ====="
sed -n "1,220p" /var/ossec/etc/rules/local_rules.xml
'
