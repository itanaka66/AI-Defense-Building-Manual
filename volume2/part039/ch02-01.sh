# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 2: Registering as Proxmox Storage
# Section: 2.1 Is the Name Free?
# Run on: pve
# Script 1 of chapter 2 in this part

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
