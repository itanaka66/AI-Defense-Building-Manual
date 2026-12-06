pct exec 109 -- bash -c '
set -e

runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 \
  -d security_workbench \
  -c "CREATE SCHEMA incident AUTHORIZATION postgres;"

echo
echo "===== VERIFY INCIDENT SCHEMA ====="

runuser -u postgres -- psql -X -d security_workbench -c "
SELECT
    schema_name,
    schema_owner
FROM information_schema.schemata
WHERE schema_name = '\''incident'\'';
"
'
