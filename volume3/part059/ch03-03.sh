# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 3: Deploying to the Service
# Section: 3.2 Restart
# Run on: VM 230
# Script 3 of chapter 3 in this part

echo "===== VM230: API STARTUP FAILURE DIAGNOSTICS ====="

echo
echo "--- 1. systemd detailed state ---"
systemctl status ai-defense-manager.service --no-pager -l
systemctl show ai-defense-manager.service \
  -p Result -p ExecMainCode -p ExecMainStatus \
  -p NRestarts -p MainPID -p ExecStart

echo
echo "--- 2. Process state ---"
ps -o pid,ppid,user,group,stat,etime,comm -p 2203
echo
echo "--- 3. Listening sockets ---"
ss -lntp | grep -E '8000|uvicorn' || true

echo
echo "--- 4. Recent startup errors (sanitized) ---"
journalctl -u ai-defense-manager.service \
  --since "15 minutes ago" --no-pager -o cat |
python3 -c '
import re, sys
for line in sys.stdin:
    if re.search(r"error|exception|traceback|failed|denied|fatal|cannot|permission|import", line, re.I):
        line = re.sub(r"(?i)(bearer\s+)[A-Za-z0-9._~-]+", r"\1[REDACTED]", line)
        line = re.sub(r"(?i)(token[=: ]+)[A-Za-z0-9._~-]{12,}", r"\1[REDACTED]", line)
        print(line.rstrip()[:1000])
'

echo
echo "--- 5. Health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED_AGAIN=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
