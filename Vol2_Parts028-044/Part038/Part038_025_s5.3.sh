read -r -p "TrueNAS管理者ユーザー名: " TN_USER
read -r -s -p "TrueNAS管理者パスワード: " TN_PASS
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
