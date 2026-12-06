echo "===== TRUENAS MANAGEMENT PORT CHECK ====="
for port in 22 80 443; do
  nc -z -w 2 192.168.0.254 "$port"
  echo "PORT_${port}_EXIT=$?"
done

echo "===== TRUENAS API RESPONSE ====="
curl -k -sS --connect-timeout 3 -o /dev/null \
  -w 'HTTPS_API_HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version
