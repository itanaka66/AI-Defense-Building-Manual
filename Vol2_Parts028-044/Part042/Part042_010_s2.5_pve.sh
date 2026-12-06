echo "===== TRUENAS ZFS SNAPSHOT LIST ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-snapshots.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/zfs/snapshot

echo
echo "===== RESPONSE STRUCTURE ====="
if jq -e 'type == "array"' /tmp/truenas-snapshots.json >/dev/null 2>&1; then
  jq '{
    total_snapshots: length,
    first_entries: .[:3]
  }' /tmp/truenas-snapshots.json

  echo
  echo "===== BACKUP DATASET SNAPSHOTS ====="
  jq '
    [
      .[]
      | select(
          .dataset == "backup"
          or (.name // "" | startswith("backup@"))
          or (.id // "" | startswith("backup@"))
        )
    ]
  ' /tmp/truenas-snapshots.json
else
  echo "RESPONSE IS NOT A JSON ARRAY"
  head -c 2000 /tmp/truenas-snapshots.json
  echo
fi

rm -f /tmp/truenas-snapshots.json
