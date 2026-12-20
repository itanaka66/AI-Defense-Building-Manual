# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 3: Comparing with Production
# Section: 3.3 Indexes, Constraints and Extensions
# Run on: pve
# Script 3 of chapter 3 in this part

for CT in 109 310; do
    echo
    echo "========================================"
    echo " CT${CT}: INDEX / CONSTRAINT / EXTENSION"
    echo "========================================"

    pct exec "$CT" -- bash -c '
    DB_LIST=$(runuser -u postgres -- psql -X -At -d postgres \
        -c "SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname")

    while IFS= read -r DB; do
        [ -n "$DB" ] || continue

        echo
        echo "--- DATABASE: $DB ---"

        echo "[INDEXES]"
        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT
            count(*),
            count(*) FILTER (WHERE NOT i.indisvalid),
            count(*) FILTER (WHERE NOT i.indisready)
        FROM pg_index i
        JOIN pg_class ic ON ic.oid = i.indexrelid
        JOIN pg_namespace n ON n.oid = ic.relnamespace
        WHERE left(n.nspname, 3) <> chr(112)||chr(103)||chr(95)
          AND n.nspname <> chr(105)||chr(110)||chr(102)||chr(111)||chr(114)||chr(109)||chr(97)||chr(116)||chr(105)||chr(111)||chr(110)||chr(95)||chr(115)||chr(99)||chr(104)||chr(101)||chr(109)||chr(97);
        "

        echo "[CONSTRAINTS: PRIMARY / FOREIGN / UNIQUE / CHECK / EXCLUSION]"
        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT
            count(*) FILTER (WHERE contype = chr(112)),
            count(*) FILTER (WHERE contype = chr(102)),
            count(*) FILTER (WHERE contype = chr(117)),
            count(*) FILTER (WHERE contype = chr(99)),
            count(*) FILTER (WHERE contype = chr(120))
        FROM pg_constraint c
        JOIN pg_namespace n ON n.oid = c.connamespace
        WHERE left(n.nspname, 3) <> chr(112)||chr(103)||chr(95)
          AND n.nspname <> chr(105)||chr(110)||chr(102)||chr(111)||chr(114)||chr(109)||chr(97)||chr(116)||chr(105)||chr(111)||chr(110)||chr(95)||chr(115)||chr(99)||chr(104)||chr(101)||chr(109)||chr(97);
        "

        echo "[EXTENSIONS]"
        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT extname, extversion
        FROM pg_extension
        ORDER BY extname;
        "
    done <<< "$DB_LIST"
    '
done
