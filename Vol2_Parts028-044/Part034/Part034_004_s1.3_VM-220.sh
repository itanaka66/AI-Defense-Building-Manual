echo "===== WAZUH API HTTPS ====="
curl -k -sS -o /dev/null \
  -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 https://127.0.0.1:55000/
