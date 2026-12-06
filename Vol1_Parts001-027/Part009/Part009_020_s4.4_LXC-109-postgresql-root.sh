sudo -u postgres psql -X -d security_workbench \
  -c '\dn+' \
  -c '\dt incident.*' \
  -c '\d+ incident.alert_events'
