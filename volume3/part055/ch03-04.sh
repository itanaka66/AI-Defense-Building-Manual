# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 3: Access Control and DoS Checks
# Section: 3.3 Preparing for High Request Volumes
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: UVICORN AND CONCURRENCY DETAIL AUDIT ====="

echo
echo "--- 1. Full service unit ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 2. Actual running process arguments ---"
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
python3 - "$PID" <<'PY'
import pathlib
import sys

pid = sys.argv[1]
raw = pathlib.Path(f"/proc/{pid}/cmdline").read_bytes()
args = raw.decode(errors="replace").split("\0")
print("PROCESS_ARGUMENTS:")
for arg in args:
    if arg:
        print(arg)
PY

echo
echo "--- 3. Analysis endpoint execution flow ---"
nl -ba app/api/analysis.py
nl -ba app/api/wazuh.py | sed -n '30,100p'

echo
echo "--- 4. Ollama request lifecycle ---"
nl -ba app/services/ai_analysis.py | sed -n '70,145p'

echo
echo "--- 5. Uvicorn concurrency controls available ---"
./venv/bin/uvicorn --help | grep -E \
  'limit-concurrency|limit-max-requests|backlog|timeout-keep-alive|workers'

echo
echo "--- 6. Existing middleware inventory ---"
grep -RInE \
  'BaseHTTPMiddleware|@app\.middleware|add_middleware|asyncio\.Lock|Semaphore|CapacityLimiter' \
  app --include='*.py' || true

echo
echo "--- 7. Runtime status ---"
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "FILES_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
