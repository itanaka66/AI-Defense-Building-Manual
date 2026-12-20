# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 5: Checking the Restored PostgreSQL
# Section: 5.1 Starting It
# Run on: pve
# Script 1 of chapter 5 in this part

echo "===== START ISOLATED TEST CONTAINER 310 ====="
pct start 310
START_EXIT=$?
echo "START_EXIT=$START_EXIT"

if [ "$START_EXIT" -eq 0 ]; then
  echo
  echo "===== CONTAINER STATUS ====="
  pct status 310

  echo
  echo "===== NETWORK CONFIGURATION ====="
  pct config 310 | grep -E '^(net[0-9]+|onboot):'

  echo
  echo "===== POSTGRESQL CLUSTER STATUS ====="
  pct exec 310 -- pg_lsclusters

  echo
  echo "===== POSTGRESQL SERVICE STATUS ====="
  pct exec 310 -- systemctl is-active postgresql
  echo "SERVICE_STATUS_EXIT=$?"

  echo
  echo "===== POSTGRESQL VERSION ====="
  pct exec 310 -- runuser -u postgres -- psql -Atqc "SELECT version();"

  echo
  echo "===== RESTORED DATABASE LIST ====="
  pct exec 310 -- runuser -u postgres -- psql -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname;"

  echo
  echo "===== RESTORED EXTENSIONS ====="
  pct exec 310 -- runuser -u postgres -- psql -Atqc \
    "SELECT current_database(), extname, extversion FROM pg_extension ORDER BY current_database(), extname;" \
    --dbname=postgres
fi
