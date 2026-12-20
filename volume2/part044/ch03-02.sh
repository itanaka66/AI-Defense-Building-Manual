# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 3: Comparing with Production
# Section: 3.2 Numbers of Tables and Views
# Run on: pve
# Script 2 of chapter 3 in this part

for CT in 109 310; do
    echo
    echo "===== CT${CT}: PER-DATABASE OBJECT COUNTS ====="

    pct exec "$CT" -- bash -c '
    DB_LIST=$(runuser -u postgres -- psql -X -At -d postgres \
        -c "SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname")

    while IFS= read -r DB; do
        [ -n "$DB" ] || continue

        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT
            current_database(),
            count(*) FILTER (WHERE c.relkind IN (chr(114), chr(112))),
            count(*) FILTER (WHERE c.relkind = chr(118)),
            count(*) FILTER (WHERE c.relkind = chr(109))
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE left(n.nspname, 3) <> chr(112)||chr(103)||chr(95)
          AND n.nspname <> chr(105)||chr(110)||chr(102)||chr(111)||chr(114)||chr(109)||chr(97)||chr(116)||chr(105)||chr(111)||chr(110)||chr(95)||chr(115)||chr(99)||chr(104)||chr(101)||chr(109)||chr(97)
          AND c.relkind IN (chr(114), chr(112), chr(118), chr(109));
        " 2>&1
    done <<< "$DB_LIST"
    '
done
