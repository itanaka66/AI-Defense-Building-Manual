# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 1: Checking the Backup System
# Section: 1.2 Restore Method and Settings Inside the Archive
# Run on: pve
# Script 2 of chapter 1 in this part

echo "===== PCT RESTORE OPTIONS ====="
pct help restore

echo
echo "===== BACKUP ARCHIVE CONTAINER CONFIG ====="
tar --use-compress-program=unzstd \
  -xOf /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst \
  ./etc/vzdump/pct.conf

echo
echo "===== STORAGE STATUS ====="
pvesm status

echo
echo "===== EXISTING CONTAINER 109 CONFIG ====="
pct config 109
