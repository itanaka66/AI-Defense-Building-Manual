psql -X -h 127.0.0.1 -U dbadmin -d security_workbench -W -c "
SELECT
    current_user,
    current_database(),
    current_timestamp;
"
