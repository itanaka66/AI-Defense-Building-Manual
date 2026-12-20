# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 1: Checking the Results of November 23
# Section: 1.2 Is NFS Mounted?
# Run on: pve
# Script 2 of chapter 1 in this part

echo "===== NFS MOUNT STATUS ====="
findmnt -T /mnt/pve/backup
mountpoint /mnt/pve/backup
systemctl status mnt-pve-backup.mount --no-pager -l

echo
echo "===== BACKUP PATH STATUS ====="
ls -ld /mnt/pve/backup
ls -la /mnt/pve/backup
df -hT /mnt/pve/backup

echo
echo "===== PROXMOX STORAGE STATUS ====="
pvesm status --storage truenas-backup

echo
echo "===== FAILED LXC 109 BACKUP TASK LOG ====="
pvenode task log 'UPID:pve:0010D698:00B3FB4F:6B032DA9:vzdump:109:root@pam:'

echo
echo "===== NFS MOUNT UNIT JOURNAL ====="
journalctl -u mnt-pve-backup.mount \
  --since "2026-11-23 01:30:00" \
  --no-pager -o short-iso
