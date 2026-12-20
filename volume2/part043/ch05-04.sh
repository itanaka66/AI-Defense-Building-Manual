# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 5: Making the Job's Temporary Directory Local
# Section: 5.5 Checking the Contents and Cleanup
# Run on: pve
# Script 4 of chapter 5 in this part

ARCHIVE="/mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst"
LOG="/var/log/vzdump/lxc-109.log"

echo "===== VERIFY ARCHIVE CONTENTS ====="
tar --use-compress-program=unzstd -tf "$ARCHIVE" | sed -n '1,30p'
TAR_LIST_EXIT=${PIPESTATUS[0]}
echo "TAR_LIST_EXIT=$TAR_LIST_EXIT"

echo
echo "===== VERIFY BACKUP LOG ====="
grep -nE '09:43:34|09:43:54|tmpdir|archive file size|Finished Backup|successfully' "$LOG" | tail -60

echo
echo "===== VERIFY TEMPORARY ARTIFACTS ====="
find /mnt/pve/backup/dump -maxdepth 1 \
  \( -name 'vzdump-lxc-109-2026_11_23-09_43_34.tmp' \
     -o -name 'vzdump-lxc-109-2026_11_23-09_43_34.tar.dat' \) \
  -print

echo
echo "===== VERIFY FINAL ARCHIVE ====="
stat -c 'FILE=%n SIZE=%s bytes MODE=%a OWNER=%U:%G' "$ARCHIVE"
