# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 4: Restoring to CTID 310
# Section: 4.1 Checks Before Restoring
# Run on: pve
# Script 1 of chapter 4 in this part

echo "===== TEST CTID 310 AVAILABILITY ====="
pct status 310
qm status 310

echo
echo "===== LOCAL-LVM STORAGE ====="
pvesm status --storage local-lvm

echo
echo "===== RESTORE COMMAND OPTIONS ====="
pct help restore

echo
echo "===== BACKUP ARCHIVE CONFIGURATION ====="
tar --use-compress-program=unzstd -xOf \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  ./etc/vzdump/pct.conf

echo
echo "===== BACKUP ARCHIVE SIZE ====="
du -h /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst
