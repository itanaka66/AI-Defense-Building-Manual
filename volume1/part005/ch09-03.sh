# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 9: Fixing the Startup Processing
# Section: 9.2 Where Rotated Files Are Kept
# Run on: security-core VM 220 (root)
# Script 3 of chapter 9 in this part

find /var/ossec/logs/alerts/2026/Nov \
  -maxdepth 1 -type f \
  -printf '%f | inode=%i | size=%s bytes\n' \
  | sort
