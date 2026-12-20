# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.3 Rotation Settings and Compressed Archives
# Run on: security-core VM 220 (root)
# Script 5 of chapter 1 in this part

echo "===== MONITORD ROTATION SETTINGS ====="
sed -n '270,305p' \
  /var/ossec/etc/internal_options.conf
