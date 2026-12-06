curl -k -sS \
  -o /dev/null \
  -w 'HTTP status: %{http_code}\nTLS verify result: %{ssl_verify_result}\nConnect time: %{time_connect}s\nTotal time: %{time_total}s\n' \
  https://127.0.0.1:55000/
