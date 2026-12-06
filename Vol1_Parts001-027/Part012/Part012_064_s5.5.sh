curl -k -sS --max-time 5 -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' https://127.0.0.1:9200/
