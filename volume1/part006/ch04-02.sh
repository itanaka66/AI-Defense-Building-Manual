# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 4: The Structure of an Actual Rotation
# Section: 4.2 The Structure of the Alert Directory
# Run on: security-core VM 220 (root)
# Script 2 of chapter 4 in this part

echo "=== ALERT DIRECTORY TREE ==="
find /var/ossec/logs/alerts -maxdepth 5 \
  -printf '%y | inode=%i | size=%s | %p\n' \
  | sort

echo
echo "=== WAZUH ROTATION MESSAGES ==="
grep -iE 'rotat|alerts\.json|alerts\.log' \
  /var/ossec/logs/ossec.log 2>/dev/null \
  | tail -50
