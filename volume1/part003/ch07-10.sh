# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 7: A Dedicated User and Read-Only Permissions
# Section: 7.5 Checking the Structure of the Alert Files
# Run on: security-core VM 220 (root)
# Script 10 of chapter 7 in this part

echo "===== ALERTS CONFIGURATION ====="
grep -n -A25 -B5 '<alerts>' /var/ossec/etc/ossec.conf

echo
echo "===== ROTATION OPTIONS ====="
grep -nE 'rotate_interval|max_output_size' \
  /var/ossec/etc/ossec.conf
