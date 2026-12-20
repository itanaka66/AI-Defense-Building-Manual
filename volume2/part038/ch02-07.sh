# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 2: Connecting to TrueNAS over NFS
# Section: 2.5 Where to Mount
# Run on: pve
# Script 7 of chapter 2 in this part

echo "===== EXISTING PROXMOX MOUNTS ====="
findmnt -R /mnt/pve

echo "===== EXISTING MOUNT DIRECTORIES ====="
ls -la /mnt/pve
