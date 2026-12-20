# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 2: Using the TrueNAS API from Proxmox
# Section: 2.1 Can We Reach the API?
# Run on: pve
# Script 1 of chapter 2 in this part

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
