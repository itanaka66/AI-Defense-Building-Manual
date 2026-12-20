# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 1: Fixing the Mount Unit
# Section: 1.2 Checking the Mismatch
# Run on: pve
# Script 4 of chapter 1 in this part

echo "===== SYSTEMD UNIT SOURCE ====="
systemctl show mnt-pve-backup.mount \
  -p FragmentPath -p SourcePath -p DropInPaths \
  -p What -p Where -p Type -p NeedDaemonReload

echo "===== UNIT FILE AND LINKS ====="
ls -l /etc/systemd/system/mnt-pve-backup.mount
ls -l /etc/systemd/system/multi-user.target.wants/mnt-pve-backup.mount

echo "===== UNIT FILE CONTENT WITH LINE NUMBERS ====="
nl -ba /etc/systemd/system/mnt-pve-backup.mount

echo "===== SYSTEMD UNIT OVERRIDES ====="
find /etc/systemd/system/mnt-pve-backup.mount.d \
  -maxdepth 2 -type f -print 2>/dev/null

echo "===== MOUNT UNIT REFERENCES ====="
grep -RniE 'mnt-pve-backup|192\.168\.0\.254:/mnt/backup' \
  /etc/systemd /run/systemd/generator /run/systemd/transient \
  /etc/pve 2>/dev/null
