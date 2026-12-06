pct exec 109 -- bash -c '
set -e

echo "===== CREATE TEST CONNECTION ====="
runuser -u postgres -- psql -X -d postgres -v ON_ERROR_STOP=1 -c "SELECT 1;"

echo
echo "===== RECENT CONNECTION LOG ====="
grep -E "connection received:|connection authenticated:" \
  /var/log/postgresql/postgresql-17-main.log \
  | tail -n 10
'
