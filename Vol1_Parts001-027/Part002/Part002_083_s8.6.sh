pct exec 109 -- bash -c '
set -e
runuser -u postgres -- psql -X -d postgres -v ON_ERROR_STOP=1 -c "SELECT pg_reload_conf();"
'
