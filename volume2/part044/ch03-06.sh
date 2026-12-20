# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 3: Comparing with Production
# Section: 3.5 The Difference in novel
# Run on: pve
# Script 6 of chapter 3 in this part

for CT in 109 310; do
    echo
    echo "===== CT${CT}: NOVEL TARGET COLUMN DEFINITIONS ====="

    pct exec "$CT" -- runuser -u postgres -- psql -X -d novel -P pager=off -c "
SELECT
    n.nspname AS schema_name,
    c.relname AS table_name,
    a.attname AS column_name,
    format_type(a.atttypid, a.atttypmod) AS data_type,
    a.attnotnull AS not_null,
    (d.adbin IS NOT NULL) AS has_default,
    a.attidentity AS identity_type,
    a.attgenerated AS generated_type
FROM pg_attribute a
JOIN pg_class c ON c.oid = a.attrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
LEFT JOIN pg_attrdef d
    ON d.adrelid = a.attrelid
   AND d.adnum = a.attnum
WHERE a.attnum > 0
  AND NOT a.attisdropped
  AND n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND a.attname IN (
      'translator_pool',
      'ollama_api_key',
      'controller_ollama_api_key'
  )
ORDER BY n.nspname, c.relname, a.attnum;
"
done
