# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 3: Mounting After Waiting for TrueNAS
# Section: 3.3 Testing the Mount
# Run on: pve
# Script 3 of chapter 3 in this part

echo "===== PRE-MOUNT SAFETY CHECK ====="
findmnt -T /mnt/pve/backup
mountpoint -q /mnt/pve/backup
echo "ALREADY_MOUNTED=$?"

echo
echo "===== CHECK STORAGE ACTIVATION BEFORE MOUNT ====="
pvesm status --storage truenas-backup

echo
echo "===== START NFS MOUNT THROUGH SYSTEMD ====="
systemctl start mnt-pve-backup.mount
MOUNT_EXIT=$?
echo "MOUNT_START_EXIT=$MOUNT_EXIT"

echo
echo "===== VERIFY ACTUAL MOUNT SOURCE ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS
mountpoint -q /mnt/pve/backup
echo "IS_MOUNTPOINT=$?"

echo
echo "===== VERIFY NFS STORAGE STATUS ====="
pvesm status --storage truenas-backup

echo
echo "===== VERIFY READ AND WRITE ACCESS ====="
if mountpoint -q /mnt/pve/backup; then
  TEST_FILE="/mnt/pve/backup/.pve-nfs-write-test-$(date +%s)"
  if printf 'PVE NFS write test\n' > "$TEST_FILE"; then
    echo "WRITE_TEST=PASS"
    cat "$TEST_FILE"
    rm -f "$TEST_FILE"
    echo "READ_DELETE_TEST=PASS"
  else
    echo "WRITE_TEST=FAIL"
  fi
else
  echo "NFS_NOT_MOUNTED: write test skipped"
fi

echo
echo "===== FINAL MOUNT UNIT STATUS ====="
systemctl status mnt-pve-backup.mount --no-pager -l
