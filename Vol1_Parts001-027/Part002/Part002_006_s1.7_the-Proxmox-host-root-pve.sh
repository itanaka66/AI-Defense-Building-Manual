pct exec 109 -- bash -c '
LOG=/var/log/postgresql/postgresql-17-main.log

echo "===== LOG EVENT COUNTS ====="
for level in PANIC FATAL ERROR WARNING LOG STATEMENT; do
    count=$(grep -cE " ${level}:" "$LOG" 2>/dev/null || true)
    printf "%-12s %s\n" "$level" "$count"
done
'
