# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 1: Fixing the Mount Unit
# Section: 1.3 Making the Unit File NFS
# Run on: pve
# Script 6 of chapter 1 in this part

BACKUP="/root/mnt-pve-backup.mount.before-nfs-20261122"

echo "===== BACKUP EXISTENCE CHECK ====="
if [ -e "$BACKUP" ]; then
  echo "ERROR: backup file already exists: $BACKUP"
else
  cp -a /etc/systemd/system/mnt-pve-backup.mount "$BACKUP"
  echo "BACKUP_CREATED=$?"
fi

echo "===== WRITE NFS MOUNT UNIT ====="
if [ -f "$BACKUP" ]; then
  cat > /etc/systemd/system/mnt-pve-backup.mount <<'EOF'
[Unit]
Description=Mount TrueNAS NFS backup storage
Wants=network-online.target
After=network-online.target

[Mount]
What=192.168.0.254:/mnt/backup
Where=/mnt/pve/backup
Type=nfs
Options=defaults,_netdev,vers=3

[Install]
WantedBy=multi-user.target
EOF
  echo "WRITE_EXIT=$?"
else
  echo "WRITE_SKIPPED: backup was not created"
fi

echo "===== VERIFY UNIT SYNTAX ====="
systemd-analyze verify /etc/systemd/system/mnt-pve-backup.mount
echo "VERIFY_EXIT=$?"

echo "===== CURRENT UNIT FILE ====="
cat /etc/systemd/system/mnt-pve-backup.mount
