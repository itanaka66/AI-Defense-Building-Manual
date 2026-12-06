echo "===== WAZUH LOG INPUT CONFIG ====="
grep -n -A 8 -B 3 '<localfile>' /var/ossec/etc/ossec.conf
