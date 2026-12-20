# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 3: Adding /ready
# Section: 3.1 How the DB Is Organized
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DATABASE PATHS / CONNECTION FUNCTIONS ====="
grep -RnE 'DB_PATH|DATABASE_PATH|sqlite3\.connect|def _connect|def initialize_database|def initialize_api_token_store' \
  app/services app/core --include='*.py' | head -70

echo
echo "===== DATABASE CONFIGURATION REFERENCES ====="
grep -RnE 'analysis\.db|api.token|data/|sqlite' \
  app/services app/core --include='*.py' | head -70

echo
echo "===== HEALTH TEST REFERENCES ====="
grep -RnE '(/health|health\()|status.*ok|readiness|liveness' \
  tests --include='*.py' | head -70

echo
echo "===== SERVICE USER AND RESTRICTIONS ====="
systemctl show ai-defense-manager.service \
  --property=User --property=Group --property=ProtectSystem \
  --property=ReadWritePaths --property=ReadOnlyPaths --no-pager
