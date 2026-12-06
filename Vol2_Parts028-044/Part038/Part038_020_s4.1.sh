echo "===== REMOUNT NFS AS READ-WRITE ====="
mount -o remount,rw /mnt/pve/backup
echo "REMOUNT_EXIT=$?"

echo "===== CURRENT MOUNT OPTIONS ====="
findmnt -no SOURCE,FSTYPE,OPTIONS /mnt/pve/backup
