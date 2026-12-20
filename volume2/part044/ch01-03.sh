# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 1: Checking the Backup System
# Section: 1.3 CTID 310 and the Thin Pool
# Run on: pve
# Script 3 of chapter 1 in this part

echo "===== PVE THIN POOL STATUS ====="
lvs -a -o vg_name,lv_name,lv_size,lv_attr,pool_lv,data_percent,metadata_percent pve

echo
echo "===== LOCAL-LVM POOL ONLY ====="
lvs -o vg_name,lv_name,lv_size,lv_attr,data_percent,metadata_percent pve/data

echo
echo "===== CT310 DISK VOLUME ====="
lvs -a | grep -E 'vm-310|snap_vm-310|LV'

echo
echo "===== CT109 DISK VOLUME ====="
lvs -a | grep -E 'vm-109|snap_vm-109|LV'

echo
echo "===== CT310 AND CT109 STATUS ====="
pct status 310
pct status 109
