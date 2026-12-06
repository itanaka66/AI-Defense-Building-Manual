echo "=== LOCATE SAVED INODE ==="
find /var/ossec/logs/alerts \
  -xdev -inum 5409146 \
  -printf 'inode=%i size=%s owner=%u:%g mode=%m path=%p\n' \
  2>&1

echo
echo "=== LIST ROTATED ALERT FILES ==="
find /var/ossec/logs/alerts/2026 \
  -type f -name '*.json' \
  -printf 'inode=%i size=%s owner=%u:%g path=%p\n' \
  2>&1 | sort

echo
echo "=== HIDDEN TEST DIRECTORY METADATA ==="
find /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd \
  -maxdepth 3 \
  -printf '%y inode=%i owner=%u:%g mode=%m path=%p\n' \
  2>&1
