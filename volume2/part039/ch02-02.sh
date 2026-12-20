# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 2: Registering as Proxmox Storage
# Section: 2.2 Registering
# Run on: pve
# Script 2 of chapter 2 in this part

echo "===== PRE-REGISTRATION SAFETY CHECK ====="
SOURCE="$(findmnt -n -o SOURCE -T /mnt/pve/backup)"
FSTYPE="$(findmnt -n -o FSTYPE -T /mnt/pve/backup)"

echo "SOURCE=$SOURCE"
echo "FSTYPE=$FSTYPE"

if [ "$SOURCE" = "192.168.0.254:/mnt/backup" ] && \
   [ "$FSTYPE" = "nfs" ] && \
   mountpoint -q /mnt/pve/backup; then

  echo "===== ADD PROXMOX DIRECTORY STORAGE ====="
  pvesm add dir truenas-backup \
    --path /mnt/pve/backup \
    --content backup \
    --is_mountpoint 1 \
    --nodes pve

  echo "===== ADD COMMAND EXIT CODE ====="
  echo "$?"

else
  echo "REGISTRATION_ABORTED: NFS mount verification failed"
fi
