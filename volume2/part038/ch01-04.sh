# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 1: LVM-thin Capacity
# Section: 1.2 Room to Grow
# Run on: pve
# Script 4 of chapter 1 in this part

echo "===== PVE DATA THIN POOL DETAILS ====="
lvs -o vg_name,lv_name,lv_size,data_percent,metadata_percent,chunksize,discards pve/data

echo "===== PVE STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo "===== PVE DATA POOL FREE SPACE ====="
vgs pve
