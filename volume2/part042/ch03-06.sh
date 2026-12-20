# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 3: Creating Snapshot Tasks
# Section: 3.6 Creating the Monthly Task
# Run on: pve
# Script 6 of chapter 3 in this part

echo "===== CREATE MONTHLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  --data-binary '{"dataset":"backup","recursive":false,"exclude":[],"lifetime_value":3,"lifetime_unit":"MONTH","naming_schema":"monthly-%Y-%m-%d_%H-%M","schedule":{"minute":"20","hour":"4","dom":"1","month":"*","dow":"*","begin":"00:00","end":"23:59"},"allow_empty":false,"enabled":true}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
