# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 1: Investigating the Current State
# Section: 1.3 HTTP Answers
# Run on: VM 220
# Script 3 of chapter 1 in this part

echo "===== WAZUH INDEXER HTTP ====="
curl -k -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 https://127.0.0.1:9200/

echo "===== WAZUH DASHBOARD HTTPS ====="
curl -k -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 https://127.0.0.1:443/

echo "===== WAZUH API HTTP ====="
curl -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 http://127.0.0.1:55000/
