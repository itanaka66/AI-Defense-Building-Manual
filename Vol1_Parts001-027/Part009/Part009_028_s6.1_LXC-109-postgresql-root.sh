echo "=== POSTGRESQL SERVICE ==="
systemctl show postgresql \
  -p ActiveState -p SubState

echo
echo "=== DATABASE CONNECTION CONFIGURATION (SAFE FIELDS ONLY) ==="
runuser -u postgres -- psql -X -d security_workbench -Atc \
"SELECT current_database(), current_user, version();" \
| cut -c1-180
