# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 1: Fixing the Mount Unit
# Section: 1.4 Making systemd Load It
# Run on: pve
# Script 7 of chapter 1 in this part

echo "===== RELOAD SYSTEMD CONFIGURATION ====="
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo "===== LOADED UNIT CONFIGURATION ====="
systemctl show mnt-pve-backup.mount \
  -p What -p Where -p Type -p ActiveState -p SubState \
  -p NeedDaemonReload -p FragmentPath

echo "===== MOUNT STATUS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== ENABLED AT BOOT ====="
systemctl is-enabled mnt-pve-backup.mount
