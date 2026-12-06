pct exec 109 -- bash -c '
LOG=/var/log/postgresql/postgresql-17-main.log

echo "===== FATAL EVENT CLASSIFICATION COUNTS ====="
for pattern in \
  "password authentication failed" \
  "authentication failed" \
  "no pg_hba.conf entry" \
  "role .* does not exist" \
  "database .* does not exist" \
  "too many connections" \
  "SSL"
do
    count=$(grep " FATAL:" "$LOG" | grep -ciE "$pattern" || true)
    printf "%-38s %s\n" "$pattern" "$count"
done
'
