# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 6: Checking the Events in the DB
# Section: 6.1 PostgreSQL and Table Privileges
# Run on: LXC 109 postgresql (root)
# Script 1 of chapter 6 in this part

echo "=== POSTGRESQL SERVICE ==="
systemctl show postgresql \
  -p ActiveState -p SubState

echo
echo "=== DATABASE CONNECTION CONFIGURATION (SAFE FIELDS ONLY) ==="
runuser -u postgres -- psql -X -d security_workbench -Atc \
"SELECT current_database(), current_user, version();" \
| cut -c1-180
