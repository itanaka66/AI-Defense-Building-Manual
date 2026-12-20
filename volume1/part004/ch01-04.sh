# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.2 Investigating the Rotation Method
# Run on: security-core VM 220 (root)
# Script 4 of chapter 1 in this part

echo "===== JSON ALERT INODE LINKS ====="
find /var/ossec/logs/alerts -xdev -inum 5409146 \
  -printf '%i %n %s %p\n' 2>/dev/null

echo
echo "===== PLAIN ALERT INODE LINKS ====="
find /var/ossec/logs/alerts -xdev -inum 5398501 \
  -printf '%i %n %s %p\n' 2>/dev/null

echo
echo "===== ARCHIVE DIRECTORY STRUCTURE ====="
find /var/ossec/logs/alerts/2026 \
  -maxdepth 4 -type f \
  -printf '%TY-%Tm-%Td %TH:%TM %s bytes %p\n' \
  2>/dev/null | tail -30
