# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 2: Investigating the Wazuh API Start Failure
# Section: 2.1 The API Logs and Processes
# Run on: VM 220
# Script 2 of chapter 2 in this part

set -euo pipefail

echo "===== 1. API LOG: ERROR AND STARTUP MESSAGES ====="
grep -aEin \
  'error|critical|fatal|failed|exception|traceback|address already in use|permission denied|started|starting|uvicorn|bind|listen' \
  /var/ossec/logs/api.log |
  tail -n 100 |
  sed -E \
    -e 's/(password|token|secret)([=: ]+)[^ ,"]+/\1\2[REDACTED]/Ig' \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g' || true

echo
echo "===== 2. API LOG LAST LINES ====="
tail -n 50 /var/ossec/logs/api.log |
  sed -E \
    -e 's/(password|token|secret)([=: ]+)[^ ,"]+/\1\2[REDACTED]/Ig' \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g'

echo
echo "===== 3. API SERVICE / PROCESS STATE ====="
systemctl status wazuh-manager.service --no-pager -l || true
pgrep -a -f 'wazuh-apid|uvicorn|fastapi' || true

echo
echo "===== API LOG INSPECTION COMPLETE ====="
