# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 3: Creating Snapshot Tasks
# Section: 3.4 Creating the Daily Task
# Run on: pve
# Script 3 of chapter 3 in this part

echo "===== CREATE DAILY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{
    "dataset": "backup",
    "recursive": false,
    "exclude": [],
    "lifetime_value": 7,
    "lifetime_unit": "DAY",
    "naming_schema": "daily-%Y-%m-%d_%H-%M",
    "schedule": {
      "minute": "0",
      "hour": "4",
      "dom": "*",
      "month": "*",
      "dow": "*",
      "begin": "00:00",
      "end": "23:59"
    },
    "allow_empty": false,
    "enabled": true
  }' \
  -o /tmp/truenas-task-daily.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
cat /tmp/truenas-task-daily.json

echo
echo "===== CREATE WEEKLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{
    "dataset": "backup",
    "recursive": false,
    "exclude": [],
    "lifetime_value": 4,
    "lifetime_unit": "WEEK",
    "naming_schema": "weekly-%Y-%m-%d_%H-%M",
    "schedule": {
      "minute": "10",
      "hour": "4",
      "dom": "*",
      "month": "*",
      "dow": "0",
      "begin": "00:00",
      "end": "23:59"
    },
    "allow_empty": false,
    "enabled": true
  }' \
  -o /tmp/truenas-task-weekly.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
cat /tmp/truenas-task-weekly.json

echo
echo "===== CREATE MONTHLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{
    "dataset": "backup",
    "recursive": false,
    "exclude": [],
    "lifetime_value": 3,
    "lifetime_unit": "MONTH",
    "naming_schema": "monthly-%Y-%m-%d_%H-%M",
    "schedule": {
      "minute": "20",
      "hour": "4",
      "dom": "1",
      "month": "*",
      "dow": "*",
      "begin": "00:00",
      "end": "23:59"
    },
    "allow_empty": false,
    "enabled": true
  }' \
  -o /tmp/truenas-task-monthly.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
cat /tmp/truenas-task-monthly.json

echo
echo "===== VERIFY REGISTERED TASKS ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -o /tmp/truenas-task-list.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask

if jq -e 'type == "array"' /tmp/truenas-task-list.json >/dev/null 2>&1; then
  jq '
    map({
      id,
      dataset,
      recursive,
      lifetime_value,
      lifetime_unit,
      naming_schema,
      schedule,
      enabled,
      allow_empty
    })
  ' /tmp/truenas-task-list.json
else
  echo "TASK_LIST_RESPONSE_INVALID"
  head -c 2000 /tmp/truenas-task-list.json
  echo
fi

rm -f /tmp/truenas-task-daily.json \
      /tmp/truenas-task-weekly.json \
      /tmp/truenas-task-monthly.json \
      /tmp/truenas-task-list.json
