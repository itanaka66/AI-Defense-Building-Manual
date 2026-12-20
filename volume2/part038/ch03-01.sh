# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 3: Mounting Read-Only
# Section: 3.1 First Attempt
# Run on: pve
# Script 1 of chapter 3 in this part

mount -t nfs \
  -o ro,vers=3,proto=tcp \
  192.168.0.254:/mnt/backup \
  /mnt/pve/backup

echo "===== MOUNT RESULT ====="
findmnt /mnt/pve/backup

echo "===== EXPORTED BACKUP CONTENTS ====="
ls -lah /mnt/pve/backup
