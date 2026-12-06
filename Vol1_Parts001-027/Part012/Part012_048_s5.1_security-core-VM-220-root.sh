curl -k -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' --max-time 5 https://127.0.0.1:55000/
