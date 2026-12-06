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
