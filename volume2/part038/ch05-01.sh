# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 5: Reading TrueNAS's Settings from Proxmox
# Section: 5.1 Management Entry Points
# Run on: pve
# Script 1 of chapter 5 in this part

echo "===== TRUENAS MANAGEMENT PORT CHECK ====="
for port in 22 80 443; do
  nc -z -w 2 192.168.0.254 "$port"
  echo "PORT_${port}_EXIT=$?"
done

echo "===== TRUENAS API RESPONSE ====="
curl -k -sS --connect-timeout 3 -o /dev/null \
  -w 'HTTPS_API_HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version
