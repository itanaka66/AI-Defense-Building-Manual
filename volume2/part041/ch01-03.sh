# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 1: Backing Up LXC 109 for the First Time
# Section: 1.3 Checking the Archive
# Run on: pve
# Script 3 of chapter 1 in this part

BACKUP="/mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst"

echo "===== ARCHIVE EXISTENCE ====="
stat "$BACKUP"

echo
echo "===== ZSTD INTEGRITY TEST ====="
zstd -t "$BACKUP"
echo "ZSTD_TEST_EXIT=$?"

echo
echo "===== ARCHIVE CONTENTS ====="
tar --use-compress-program=unzstd -tf "$BACKUP" | head -30
echo "TAR_LIST_EXIT=${PIPESTATUS[0]}"

echo
echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== PROXMOX BACKUP JOB STATE ====="
pvesh get /cluster/backup --output-format json

echo
echo "===== POSTGRESQL TIMER STATE ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
