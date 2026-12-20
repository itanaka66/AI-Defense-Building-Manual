# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 5: Reading TrueNAS's Settings from Proxmox
# Section: 5.4 NFS Settings, Shares and Datasets
# Run on: pve
# Script 4 of chapter 5 in this part

read -r -p "TrueNAS admin username: " TN_USER
read -r -s -p "TrueNAS admin password: " TN_PASS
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
