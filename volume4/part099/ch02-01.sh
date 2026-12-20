# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 99 — Chapter 2: Running a Real LLM
# Section: 2.1 Connection Target and Model
# Run on: VM 230
# Script 1 of chapter 2 in this part

set -e

echo "===== SHADOW CONFIG ENV PREFIX ====="
sed -n '1,100p' /opt/ai-defense-manager/app/core/config.py

echo
echo "===== OLLAMA AVAILABLE MODELS ====="
curl -fsS --max-time 5 \
  http://192.168.0.180:11434/api/tags |
  /opt/ai-defense-manager/venv/bin/python -c '
import json,sys
data=json.load(sys.stdin)
for model in data.get("models", []):
    print(model.get("name", "unknown"))
'

echo
echo "===== SHADOW UVICORN PROCESS ENV (SAFE FIELDS) ====="
PID_FILE=/var/tmp/ai-defense-manager-shadow/data/uvicorn.pid
if [ -r "$PID_FILE" ]; then
  PID=$(cat "$PID_FILE")
  tr '\0' '\n' < "/proc/$PID/environ" |
    grep -E '^(AIDM_OLLAMA_BASE_URL|AIDM_ANALYSIS_TIMEOUT_SECONDS)=' ||
    true
fi
