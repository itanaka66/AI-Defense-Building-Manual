# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 1: Backing Up LXC 109 for the First Time
# Section: 1.2 Running the Backup
# Run on: pve
# Script 2 of chapter 1 in this part

echo "===== START LXC 109 FIRST BACKUP ====="
vzdump 109 \
  --storage truenas-backup \
  --mode snapshot \
  --compress zstd

BACKUP_EXIT=$?
echo
echo "===== BACKUP EXIT CODE ====="
echo "BACKUP_EXIT=$BACKUP_EXIT"

echo
echo "===== BACKUP FILES ====="
ls -lh /mnt/pve/backup/dump/ | tail -20
