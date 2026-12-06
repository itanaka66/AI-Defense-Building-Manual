echo "===== EXISTING STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo "===== STORAGE ID COLLISION CHECK ====="
if grep -qE '^[[:space:]]*(dir|nfs|pbs|cifs):[[:space:]]+truenas-backup([[:space:]]|$)' /etc/pve/storage.cfg; then
  echo "COLLISION: truenas-backup already exists"
else
  echo "NO_COLLISION"
fi

echo "===== CURRENT STORAGE STATUS ====="
pvesm status
