# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 4: Checking the Backup
# Section: 4.3 Does Proxmox Recognize It as a Backup?
# Run on: pve
# Script 3 of chapter 4 in this part

echo "===== LOCAL BACKUP VOLUME ====="
pvesm list local --content backup

echo "===== BACKUP CONFIG VIA VOLUME ID ====="
pvesm extractconfig local:backup/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst
