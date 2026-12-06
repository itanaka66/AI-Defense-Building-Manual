read -r -p "TrueNAS管理者ユーザー名: " TN_USER
read -r -s -p "TrueNAS管理者パスワード: " TN_PASS
echo

echo "===== TRUENAS API AUTHENTICATION ====="
HTTP_CODE=$(
  curl -k -sS --connect-timeout 5 \
    -u "$TN_USER:$TN_PASS" \
    -o /tmp/truenas-api-auth-check.json \
    -w '%{http_code}' \
    https://192.168.0.254/api/v2.0/system/version
)
echo "HTTP_STATUS=$HTTP_CODE"

if [ "$HTTP_CODE" = "200" ]; then
  echo "===== TRUENAS VERSION ====="
  jq . /tmp/truenas-api-auth-check.json
else
  echo "API authentication was not successful."
fi

rm -f /tmp/truenas-api-auth-check.json
unset TN_USER TN_PASS
