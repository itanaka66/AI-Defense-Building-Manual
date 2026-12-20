# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 5: Reading TrueNAS's Settings from Proxmox
# Section: 5.3 The API's Paths
# Run on: pve
# Script 3 of chapter 5 in this part

read -r -p "TrueNAS admin username: " TN_USER
read -r -s -p "TrueNAS admin password: " TN_PASS
echo

curl -k -sS --connect-timeout 10 \
  -u "$TN_USER:$TN_PASS" \
  -o /tmp/truenas-api-schema.json \
  -w 'HTTP_STATUS=%{http_code}\nCONTENT_TYPE=%{content_type}\n' \
  https://192.168.0.254/api/v2.0

echo "===== API SCHEMA STRUCTURE ====="
jq '{
  swagger,
  openapi,
  info,
  basePath,
  nfs_paths: ((.paths // {}) | keys | map(select(test("nfs|sharing|dataset"; "i"))))
}' /tmp/truenas-api-schema.json

rm -f /tmp/truenas-api-schema.json
unset TN_USER TN_PASS
