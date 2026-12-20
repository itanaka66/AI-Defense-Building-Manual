# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 2: The Backup Method
# Section: 2.2 Can local-lvm Take Snapshots?
# Run on: pve
# Script 5 of chapter 2 in this part

echo "===== LVM THIN POOL STATUS ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent

echo "===== PHYSICAL VOLUME STATUS ====="
pvs
