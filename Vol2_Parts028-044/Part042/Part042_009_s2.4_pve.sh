echo "===== TRUENAS SNAPSHOT API PATH INVENTORY ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-openapi.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0

echo
echo "===== SNAPSHOT-RELATED ENDPOINTS ====="
if jq -e '.paths | type == "object"' /tmp/truenas-openapi.json >/dev/null 2>&1; then
  jq -r '
    .paths
    | to_entries[]
    | select(.key | test("snapshot"; "i"))
    | .key as $path
    | .value
    | to_entries[]
    | select(.key | IN("get","post","put","delete"))
    | [
        $path,
        (.key | ascii_upcase),
        (.value.summary // ""),
        (.value.description // "" | split("\n")[0])
      ]
    | @tsv
  ' /tmp/truenas-openapi.json
else
  echo "OPENAPI_JSON_INVALID"
  head -c 1500 /tmp/truenas-openapi.json
  echo
fi

rm -f /tmp/truenas-openapi.json
