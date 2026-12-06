echo "===== TRUENAS HTTPS API V2 ====="
curl -k -sS --connect-timeout 5 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version

echo
echo "===== TRUENAS HTTPS API V1 ====="
curl -k -sS --connect-timeout 5 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v1.0/system/version

echo
echo "===== TRUENAS HTTPS ROOT ====="
curl -k -sS -o /dev/null \
  --connect-timeout 5 --max-time 10 \
  -w 'HTTP_STATUS=%{http_code} CONNECT=%{time_connect}s TLS=%{time_appconnect}s\n' \
  https://192.168.0.254/
