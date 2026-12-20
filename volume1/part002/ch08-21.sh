# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 21 of chapter 8 in this part

pct exec 109 -- bash -c '
set -e

FILE=/tmp/postgresql-wazuh-filter-integrated.py

chown root:root "$FILE"
chmod 750 "$FILE"

python3 -m py_compile "$FILE"

echo "===== INTEGRATED FILTER ====="
stat -c "%U:%G %a %s bytes %n" "$FILE"
sha256sum "$FILE"

echo
echo "===== MAIN FUNCTION ====="
grep -nE "^def (classify|main)|^if __name__" "$FILE"

echo
echo "===== SYNTAX ====="
echo "PYTHON SYNTAX OK"
'
