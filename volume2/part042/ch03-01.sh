# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 3: Creating Snapshot Tasks
# Section: 3.1 Fields for Creating a Task
# Run on: pve
# Script 1 of chapter 3 in this part

echo "===== TRUENAS PERIODIC SNAPSHOT POST SCHEMA ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-openapi.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0

echo
echo "===== POST REQUEST BODY ====="
jq '
  .paths["/pool/snapshottask"].post
  | {
      summary,
      description,
      requestBody,
      responses
    }
' /tmp/truenas-openapi.json

echo
echo "===== REFERENCED SNAPSHOT TASK SCHEMAS ====="
jq '
  .components.schemas
  | with_entries(
      select(.key | test("snapshottask|snapshot_task|periodic"; "i"))
    )
' /tmp/truenas-openapi.json

rm -f /tmp/truenas-openapi.json
