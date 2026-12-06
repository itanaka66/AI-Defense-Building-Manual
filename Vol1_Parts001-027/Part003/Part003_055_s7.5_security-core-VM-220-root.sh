echo "===== ALERT DIRECTORY TREE ====="
find /var/ossec/logs/alerts -maxdepth 5 \
  -printf '%y inode=%i links=%n size=%s %p\n' | sort

echo
echo "===== ALERTS.JSON LINK DETAILS ====="
stat -c 'inode=%i links=%h size=%s type=%F name=%n' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "===== FILES SHARING ALERTS.JSON INODE ====="
find /var/ossec/logs/alerts -xdev -inum \
  "$(stat -c '%i' /var/ossec/logs/alerts/alerts.json)" \
  -printf '%i %n %s %p\n'
