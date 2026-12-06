pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT
    '\''security_workbench'\'' AS role,
    has_schema_privilege(
        '\''security_workbench'\'',
        '\''public'\'',
        '\''USAGE'\''
    ) AS public_usage,
    has_schema_privilege(
        '\''security_workbench'\'',
        '\''public'\'',
        '\''CREATE'\''
    ) AS public_create,
    '\''postgres'\'' AS admin_role,
    has_schema_privilege(
        '\''postgres'\'',
        '\''public'\'',
        '\''CREATE'\''
    ) AS postgres_create;
"
'
