# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 2: Building the Shadow Environment
# Section: 2.4 Checks Before Starting
# Run on: VM 230
# Script 5 of chapter 2 in this part

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== HARDCODED PRODUCTION DATABASE PATHS ====="
grep -R -n --include='*.py' \
  '/opt/ai-defense-manager/data/ai-defense.db' \
  "$SHADOW/app" || true

echo
echo "===== DATABASE PATH IMPORTS ====="
grep -R -n --include='*.py' \
  'from app.services.analysis_history import.*DB_PATH\|import DB_PATH' \
  "$SHADOW/app" || true

echo
echo "===== APPLICATION LIFESPAN AND STARTUP ====="
grep -n -A100 -B15 \
  'lifespan\|startup\|initialize_database\|initialize_api_token_store' \
  "$SHADOW/app/main.py"

echo
echo "===== BACKGROUND TASK AND WORKER STARTUP REFERENCES ====="
grep -R -n --include='*.py' \
  'create_task\|BackgroundTasks\|notification_worker\|dependency_monitor\|execution_timeout' \
  "$SHADOW/app/main.py" "$SHADOW/app"

echo
echo "===== EXTERNAL SERVICE DEFAULTS (NAMES ONLY) ====="
grep -n -E \
  'ollama_base_url|wazuh_base_url|wazuh_relay_base_url|smtp_enabled|smtp_host|postgres_host' \
  "$SHADOW/app/core/config.py"
