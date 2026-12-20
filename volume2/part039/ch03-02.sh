# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 3: Investigating What to Back Up
# Section: 3.2 Disk Configuration
# Run on: pve
# Script 2 of chapter 3 in this part

echo "===== VM DISK CONFIGURATIONS ====="
for id in 101 102 104 126 220 230; do
  echo
  echo "--- VM $id ---"
  qm config "$id" | grep -E '^(name|boot|bios|machine|scsi[0-9]+|sata[0-9]+|virtio[0-9]+|ide[0-9]+|efidisk[0-9]+|tpmstate[0-9]+|unused[0-9]+):'
done

echo
echo "===== LXC ROOTFS AND MOUNT CONFIGURATIONS ====="
for id in 103 105 107 108 109 111 113 114 115 118 119 120 121 123 129 134 140 141 147 199 200 201 204 205 206 208 209 350; do
  echo
  echo "--- LXC $id ---"
  pct config "$id" | grep -E '^(hostname|rootfs|mp[0-9]+|unused[0-9]+|unprivileged|features):'
done

echo
echo "===== NFS BACKUP STORAGE CONTENT ====="
pvesm list truenas-backup
