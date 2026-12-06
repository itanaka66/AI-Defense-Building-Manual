read -r -p "TrueNAS管理者ユーザー名: " TN_USER
read -r -s -p "TrueNAS管理者パスワード: " TN_PASS
echo

AUTH_CFG=$(mktemp)
chmod 600 "$AUTH_CFG"
printf 'user = "%s:%s"\n' "$TN_USER" "$TN_PASS" > "$AUTH_CFG"
unset TN_PASS

echo "===== EXISTING NFS SHARE ====="
curl -k -sS --connect-timeout 10 \
  --config "$AUTH_CFG" \
  https://192.168.0.254/api/v2.0/sharing/nfs \
  | jq '[.[] | {
      id, paths, enabled, ro, alldirs,
      networks, hosts,
      maproot_user, maproot_group,
      mapall_user, mapall_group
    }]'

echo "===== PARENT DATASET PROPERTIES ====="
curl -k -sS --connect-timeout 10 \
  --config "$AUTH_CFG" \
  https://192.168.0.254/api/v2.0/pool/dataset/id/backup \
  | jq '{
      id, mountpoint, type, acltype, aclmode,
      compression, sync, readonly, casesensitivity
    }'

rm -f "$AUTH_CFG"
unset TN_USER AUTH_CFG
