# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 3: Safety Checks
# Section: 3.3 DB Isolation and Production
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm that the shadow DB connection target is separated from the production DB
# Changes: none (read-only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

echo "===== SHADOW DB CONFIGURATION ====="
grep -nE 'DB_PATH|ai-defense-shadow\.db|ai-defense\.db' \
  app/services/analysis_history.py \
  app/services/api_tokens.py

echo "===== DATABASE FILES ====="
stat -c '%n | owner=%U:%G | mode=%a | size=%s' \
  /var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db \
  /opt/ai-defense-manager/data/ai-defense.db

echo "===== SHADOW DATABASE IDENTITY ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
from app.services import analysis_history

shadow = Path("/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db").resolve()
production = Path("/opt/ai-defense-manager/data/ai-defense.db").resolve()
configured = Path(analysis_history.DB_PATH).resolve()

print("CONFIGURED_DB:", configured)
print("SHADOW_DB:", shadow)
print("PRODUCTION_DB:", production)
print("SHADOW_CONFIG_MATCH:", configured == shadow)
print("SHADOW_PRODUCTION_DISTINCT:", shadow != production)

if configured != shadow or shadow == production:
    raise SystemExit("DATABASE_ISOLATION_CHECK_FAILED")

print("DATABASE_ISOLATION_CHECK_OK")
PY
