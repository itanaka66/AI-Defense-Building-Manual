# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.1 Fixing the Prototype
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 8 in this part

pct exec 109 -- bash -c '
set -e

FILE=/tmp/postgresql-wazuh-filter-ip.py

sed -i "/(?P<pid>/c\\    r\" \\\\[(?P<pid>\\\\d+)\\\\]\\\\s+\"" "$FILE"
sed -i "s/event\\[\"source_ip\"\\]/event[\"srcip\"]/" "$FILE"

python3 -m py_compile "$FILE"

echo "===== PREFIX ====="
sed -n "11,16p" "$FILE"

echo
echo "===== IP FIELD ====="
grep -nE "srcip|source_ip" "$FILE"

echo
echo "===== SYNTAX ====="
echo PASS
'
