# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 3: Starting the Shadow API
# Run on: VM 230
# Script 1 of chapter 3 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
PYTHON=/opt/ai-defense-manager/venv/bin/python
UVICORN=/opt/ai-defense-manager/venv/bin/uvicorn

echo "===== PRE-START CHECK ====="
if ss -ltn | grep -q '127.0.0.1:8001'; then
  echo "ABORT: port 8001 is already occupied"
  exit 1
fi

runuser -u ai-defense -- test -r "$SHADOW/app/main.py"
runuser -u ai-defense -- test -w "$SHADOW/data"
"$PYTHON" -m pip check

echo
echo "===== START ISOLATED API ====="
runuser -u ai-defense -- sh -c "
  cd '$SHADOW'
  env \
    PYTHONPATH='$SHADOW' \
    AIDM_API_HOST=127.0.0.1 \
    AIDM_API_PORT=8001 \
    AIDM_OLLAMA_BASE_URL=http://127.0.0.1:1/ \
    AIDM_WAZUH_RELAY_BASE_URL=https://127.0.0.1:1/ \
    AIDM_SMTP_ENABLED=false \
    nohup '$UVICORN' app.main:app \
      --app-dir '$SHADOW' \
      --host 127.0.0.1 \
      --port 8001 \
      --limit-concurrency 4 \
      --backlog 16 \
      --timeout-keep-alive 5 \
      > '$SHADOW/data/uvicorn.log' 2>&1 \
      < /dev/null &
  echo \$! > '$SHADOW/data/uvicorn.pid'
"

sleep 2

echo
echo "===== SHADOW PROCESS ====="
PID=$(cat "$SHADOW/data/uvicorn.pid")
ps -p "$PID" -o pid,user,lstart,etime,args

echo
echo "===== LISTENER ====="
ss -ltnp | grep '127.0.0.1:8001' || true

echo
echo "===== HEALTH ====="
curl --max-time 3 -sS -i http://127.0.0.1:8001/health

echo
echo "===== READINESS ====="
curl --max-time 3 -sS -i http://127.0.0.1:8001/ready

echo
echo "===== RECENT SHADOW LOG ====="
tail -30 "$SHADOW/data/uvicorn.log"
