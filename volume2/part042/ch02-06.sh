# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 2: Using the TrueNAS API from Proxmox
# Section: 2.6 Current Snapshot Tasks
# Run on: pve
# Script 6 of chapter 2 in this part

echo "===== TRUENAS PERIODIC SNAPSHOT TASKS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-snapshottasks.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask

echo
echo "===== TASK CONFIGURATION ====="
if jq -e 'type == "array"' /tmp/truenas-snapshottasks.json >/dev/null 2>&1; then
  jq '
    map({
      id,
      dataset,
      recursive,
      lifetime_value,
      lifetime_unit,
      naming_schema,
      enabled,
      schedule,
      begin,
      end_time: ."end",
      exclude
    })
  ' /tmp/truenas-snapshottasks.json
else
  echo "UNEXPECTED_RESPONSE"
  head -c 2000 /tmp/truenas-snapshottasks.json
  echo
fi

rm -f /tmp/truenas-snapshottasks.json
