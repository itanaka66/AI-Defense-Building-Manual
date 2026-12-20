# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 5: Deciding the Schedule
# Section: 5.2 Proxmox's Version and Backup Job Features
# Run on: pve
# Script 2 of chapter 5 in this part

echo "===== PROXMOX VERSION ====="
pveversion -v

echo
echo "===== VZDUMP COMMAND OPTIONS ====="
vzdump 109 --help 2>&1

echo
echo "===== PROXMOX BACKUP API ====="
pvesh get /cluster/backup --output-format json 2>&1

echo
echo "===== SYSTEMD VERSION ====="
systemctl --version | head -1
