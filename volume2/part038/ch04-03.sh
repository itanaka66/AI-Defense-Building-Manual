# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 4: Can We Write?
# Section: 4.3 Owner of the Shared Directory
# Run on: pve
# Script 3 of chapter 4 in this part

echo "===== NFS SHARE DIRECTORY PERMISSIONS ====="
stat -c 'PATH=%n OWNER=%U GROUP=%G MODE=%a (%A) UID=%u GID=%g' /mnt/pve/backup

echo "===== NUMERIC OWNERSHIP ====="
ls -ldn /mnt/pve/backup

echo "===== NFS EXPORT ====="
showmount -e 192.168.0.254
