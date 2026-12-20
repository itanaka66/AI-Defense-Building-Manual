# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 2: Why NFS Was Not Mounted
# Section: 2.1 TrueNAS and the Logs
# Run on: pve
# Script 1 of chapter 2 in this part

echo "===== NETWORK ROUTE TO TRUENAS ====="
ip route get 192.168.0.254

echo
echo "===== TRUENAS PING ====="
ping -c 3 -W 2 192.168.0.254

echo
echo "===== RPC SERVICES ====="
if command -v rpcinfo >/dev/null 2>&1; then
  timeout 10 rpcinfo -p 192.168.0.254
else
  echo "rpcinfo command not installed"
fi

echo
echo "===== NFS EXPORTS ====="
if command -v showmount >/dev/null 2>&1; then
  timeout 10 showmount -e 192.168.0.254
else
  echo "showmount command not installed"
fi

echo
echo "===== TRUENAS HTTPS API ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 15 \
  --user root \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version
