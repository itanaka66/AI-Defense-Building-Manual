# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 4: Checking the Backup
# Section: 4.2 Does It Contain PostgreSQL's Data?
# Run on: pve
# Script 2 of chapter 4 in this part

echo "===== PROXMOX BACKUP METADATA ====="
pvesm extractconfig /var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst

echo "===== POSTGRESQL BACKUP CONTENTS ====="
tar --zstd -tf /var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst \
  | grep -E '^(\./)?var/lib/postgresql/|^(\./)?etc/postgresql/' \
  | head -n 30
