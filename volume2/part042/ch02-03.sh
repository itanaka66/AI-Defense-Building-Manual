# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 2: Using the TrueNAS API from Proxmox
# Section: 2.3 The Backup Dataset
# Run on: pve
# Script 3 of chapter 2 in this part

echo "===== TRUENAS DATASET API RAW STRUCTURE ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/dataset |
jq '
  if type == "array" then
    .[] | {
      name,
      mountpoint,
      encrypted,
      encryption,
      encryptionroot,
      key_loaded,
      compression,
      acltype
    }
  else
    .
  end
'
