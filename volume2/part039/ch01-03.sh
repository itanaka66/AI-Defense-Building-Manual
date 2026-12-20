# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 1: Fixing the Mount Unit
# Section: 1.2 Checking the Mismatch
# Run on: pve
# Script 3 of chapter 1 in this part

echo "===== KERNEL MOUNT TABLE ====="
grep -E ' /mnt/pve/backup ' /proc/mounts

echo "===== FINDMNT DETAILS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== SYSTEMD MOUNT PROPERTIES ====="
systemctl show mnt-pve-backup.mount \
  -p ActiveState -p SubState -p What -p Where -p Type -p FragmentPath

echo "===== UUID DEVICE CHECK ====="
blkid -U 8cab893f-75f0-478d-842b-e94558853d14

echo "===== BLOCK DEVICE DETAILS ====="
lsblk -o NAME,TYPE,FSTYPE,UUID,SIZE,MOUNTPOINTS
