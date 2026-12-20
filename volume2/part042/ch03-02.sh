# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 3: Creating Snapshot Tasks
# Section: 3.2 Dataset Hierarchy
# Run on: pve
# Script 2 of chapter 3 in this part

echo "===== TRUENAS BACKUP DATASET HIERARCHY ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-datasets.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/dataset

echo
echo "===== BACKUP DATASET AND CHILD DATASETS ====="
if jq -e 'type == "array"' /tmp/truenas-datasets.json >/dev/null 2>&1; then
  jq '
    [
      .[]
      | select(
          .name == "backup"
          or (.name | startswith("backup/"))
        )
      | {
          name,
          mountpoint,
          type,
          encrypted,
          used,
          available,
          acltype
        }
    ]
    | sort_by(.name)
  ' /tmp/truenas-datasets.json
else
  echo "UNEXPECTED_RESPONSE"
  head -c 2000 /tmp/truenas-datasets.json
  echo
fi

rm -f /tmp/truenas-datasets.json
