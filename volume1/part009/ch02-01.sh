# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 2: The Second Cause: The Saved inode Had Disappeared
# Section: 2.2 Looking for the Saved inode
# Run on: security-core VM 220 (root)
# Script 1 of chapter 2 in this part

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
