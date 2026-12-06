echo "===== DELETE DUPLICATE SNAPSHOT TASK ID 2 ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -X DELETE \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask/id/2

echo
echo "===== VERIFY REMAINING SNAPSHOT TASKS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  https://192.168.0.254/api/v2.0/pool/snapshottask |
jq -r '.[] | [
  "ID=\(.id)",
  "NAME=\(.naming_schema)",
  "HOUR=\(.schedule.hour)",
  "MINUTE=\(.schedule.minute)",
  "ENABLED=\(.enabled)"
] | join(" ")'
