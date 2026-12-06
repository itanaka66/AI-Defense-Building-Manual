curl -k -sS --max-time 10 -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' https://127.0.0.1:55000/openapi.json
