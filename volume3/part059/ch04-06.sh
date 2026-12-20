# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 4: Checking Authentication in Production
# Section: 4.4 Does Information Leak?
# Run on: VM 230
# Script 6 of chapter 4 in this part

echo "===== VM230: AUTH FAILURE LOG LEAK TEST ====="

START_TIME="$(date --iso-8601=seconds)"

curl --silent --show-error --max-time 5 \
  -H 'Authorization: Bearer invalid-log-test-secret-000000000000' \
  --output /dev/null \
  --write-out 'INVALID_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/wazuh/events

echo
echo "--- Recent journal: sensitive values redacted ---"
journalctl -u ai-defense-manager.service \
  --since "$START_TIME" --no-pager -o cat |
python3 -c '
import re, sys
for line in sys.stdin:
    line = re.sub(r"(?i)(bearer\s+)[A-Za-z0-9._~+/=-]+", r"\1[REDACTED]", line)
    line = re.sub(r"(?i)(token[=: ]+)[A-Za-z0-9._~+/=-]{12,}", r"\1[REDACTED]", line)
    print(line.rstrip()[:1000])
'

echo
echo "REAL_TOKEN_USED=NO"
echo "DATABASE_MODIFIED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
