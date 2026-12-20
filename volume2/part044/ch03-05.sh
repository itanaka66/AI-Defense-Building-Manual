# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 3: Comparing with Production
# Section: 3.5 The Difference in novel
# Run on: pve
# Script 5 of chapter 3 in this part

echo "===== NOVEL SCHEMA DIFFERENCE CHECK ====="

WORKDIR="$(mktemp -d /var/tmp/novel-schema-diff.XXXXXX)"
echo "WORKDIR=$WORKDIR"

echo
echo "===== EXPORT CT109 ====="
pct exec 109 -- runuser -u postgres -- \
  pg_dump --schema-only --dbname=novel \
  > "$WORKDIR/ct109.raw.sql" \
  2> "$WORKDIR/ct109.stderr"
echo "CT109_PG_DUMP_EXIT=$?"

echo
echo "===== EXPORT CT310 ====="
pct exec 310 -- runuser -u postgres -- \
  pg_dump --schema-only --dbname=novel \
  > "$WORKDIR/ct310.raw.sql" \
  2> "$WORKDIR/ct310.stderr"
echo "CT310_PG_DUMP_EXIT=$?"

echo
echo "===== NORMALIZE DUMP HEADERS ====="
sed '/^\\restrict /d; /^\\unrestrict /d' \
  "$WORKDIR/ct109.raw.sql" > "$WORKDIR/ct109.sql"
sed '/^\\restrict /d; /^\\unrestrict /d' \
  "$WORKDIR/ct310.raw.sql" > "$WORKDIR/ct310.sql"

echo
echo "===== DUMP SIZES ====="
wc -c "$WORKDIR/ct109.sql" "$WORKDIR/ct310.sql"

echo
echo "===== STDERR ====="
cat "$WORKDIR/ct109.stderr"
cat "$WORKDIR/ct310.stderr"

echo
echo "===== SCHEMA DIFF ====="
diff -u "$WORKDIR/ct109.sql" "$WORKDIR/ct310.sql" | head -240
echo "DIFF_EXIT=${PIPESTATUS[0]}"

echo
echo "===== TEMPORARY FILES ====="
echo "$WORKDIR"
