# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 4: Why the LXC 109 Backup Failed
# Section: 4.3 TrueNAS ACLs and the NFS Share
# Run on: pve
# Script 3 of chapter 4 in this part

echo "===== TRUENAS ACL: BACKUP DATASET ROOT (POST) ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  -d '{"path":"/mnt/backup"}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  'https://192.168.0.254/api/v2.0/filesystem/getacl'

echo
echo "===== TRUENAS ACL: DUMP DIRECTORY (POST) ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  -d '{"path":"/mnt/backup/dump"}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  'https://192.168.0.254/api/v2.0/filesystem/getacl'
