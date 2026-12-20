# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 2: Building the Shadow Environment
# Section: 2.4 Checks Before Starting
# Run on: VM 230
# Script 6 of chapter 2 in this part

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== DATABASE INITIALIZATION AND MIGRATION ====="
sed -n '1,280p' "$SHADOW/app/services/analysis_history.py"

echo
echo "===== API ANALYSIS EXTERNAL CALL PATHS ====="
grep -n -E -B4 -A8 \
  'httpx|AsyncClient|ollama|wazuh|relay|requests\.' \
  "$SHADOW/app/services/ai_analysis.py" \
  "$SHADOW/app/api/analysis.py" \
  "$SHADOW/app/api/wazuh.py" 2>/dev/null | head -120

echo
echo "===== CONFIGURATION ENVIRONMENT OVERRIDES ====="
sed -n '1,100p' "$SHADOW/app/core/config.py"

echo
echo "===== SHADOW DB PATH CONSISTENCY ====="
grep -R -n --include='*.py' \
  'DB_PATH[[:space:]]*=' "$SHADOW/app"

echo
echo "===== SHADOW DB AND SOURCE OWNERSHIP ====="
stat -c '%A %U:%G %n' \
  "$SHADOW" "$SHADOW/app" "$SHADOW/data" \
  "$SHADOW/data/ai-defense-shadow.db"
