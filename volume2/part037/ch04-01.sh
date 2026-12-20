# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 4: Checking the Backup
# Section: 4.1 Is the Archive Intact?
# Run on: pve
# Script 1 of chapter 4 in this part

BACKUP="/var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst"

echo "===== BACKUP FILE ====="
stat -c 'File: %n%nSize: %s bytes%nModified: %y' "$BACKUP"

echo "===== ZSTD INTEGRITY TEST ====="
zstd -t "$BACKUP"
echo "ZSTD_TEST_EXIT=$?"

echo "===== TAR ARCHIVE LIST TEST ====="
tar --zstd -tf "$BACKUP" > /tmp/lxc109-backup-filelist.txt
echo "TAR_LIST_EXIT=$?"
echo "ARCHIVE_ENTRY_COUNT=$(wc -l < /tmp/lxc109-backup-filelist.txt)"
head -n 15 /tmp/lxc109-backup-filelist.txt
