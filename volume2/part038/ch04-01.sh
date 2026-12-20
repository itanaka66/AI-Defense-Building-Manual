# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 4: Can We Write?
# Section: 4.1 Remounting Read-Write
# Run on: pve
# Script 1 of chapter 4 in this part

echo "===== REMOUNT NFS AS READ-WRITE ====="
mount -o remount,rw /mnt/pve/backup
echo "REMOUNT_EXIT=$?"

echo "===== CURRENT MOUNT OPTIONS ====="
findmnt -no SOURCE,FSTYPE,OPTIONS /mnt/pve/backup
