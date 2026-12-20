# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 7: A Dedicated User and Read-Only Permissions
# Section: 7.5 Checking the Structure of the Alert Files
# Run on: security-core VM 220 (root)
# Script 11 of chapter 7 in this part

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
