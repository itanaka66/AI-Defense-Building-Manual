read -r -p "TrueNAS管理者ユーザー名: " TN_USER
read -r -s -p "TrueNAS管理者パスワード: " TN_PASS
echo

echo "===== NFS SERVICE CONFIGURATION ====="
curl -k -sS --connect-timeout 10 \
  -u "$TN_USER:$TN_PASS" \
  https://192.168.0.254/api/v2.0/nfs | jq .

echo "===== NFS SHARE LIST ====="
curl -k -sS --connect-timeout 10 \
  -u "$TN_USER:$TN_PASS" \
  https://192.168.0.254/api/v2.0/sharing/nfs | jq .

echo "===== DATASET LIST ====="
curl -k -sS --connect-timeout 10 \
  -u "$TN_USER:$TN_PASS" \
  https://192.168.0.254/api/v2.0/pool/dataset \
  | jq '[.[] | {
      id,
      name,
      mountpoint,
      aclmode,
      acltype,
      readonly
    }]'

unset TN_USER TN_PASS
