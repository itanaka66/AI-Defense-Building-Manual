# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 2: Using the TrueNAS API from Proxmox
# Section: 2.2 Checking Authentication
# Run on: pve
# Script 2 of chapter 2 in this part

echo "===== TRUENAS API AUTHENTICATION TEST ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 10 \
  --user root \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version

echo "===== API TEST COMPLETED ====="
