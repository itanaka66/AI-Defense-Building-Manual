echo "===== CREATE WEEKLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  --data-binary '{"dataset":"backup","recursive":false,"exclude":[],"lifetime_value":4,"lifetime_unit":"WEEK","naming_schema":"weekly-%Y-%m-%d_%H-%M","schedule":{"minute":"10","hour":"4","dom":"*","month":"*","dow":"0","begin":"00:00","end":"23:59"},"allow_empty":false,"enabled":true}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
