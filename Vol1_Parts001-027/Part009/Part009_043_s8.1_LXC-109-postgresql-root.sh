sudo -u postgres psql -X -d security_workbench -v ON_ERROR_STOP=1 -c "
GRANT USAGE ON SCHEMA incident TO dbadmin;
GRANT SELECT ON TABLE incident.alert_events TO dbadmin;
"
