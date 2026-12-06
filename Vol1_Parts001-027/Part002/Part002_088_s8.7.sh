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
