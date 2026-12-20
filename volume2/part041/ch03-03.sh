# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 3: Investigating the Thin Pool
# Section: 3.2 Is There Capacity to Add?
# Run on: pve
# Script 3 of chapter 3 in this part

echo "===== ALL PHYSICAL DISKS ====="
lsblk -d -o NAME,SIZE,MODEL,SERIAL,TYPE

echo
echo "===== ALL PARTITIONS ====="
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS

echo
echo "===== ALL VOLUME GROUPS ====="
vgs -o vg_name,vg_size,vg_free,pv_count,lv_count

echo
echo "===== ALL PHYSICAL VOLUMES ====="
pvs -o pv_name,vg_name,pv_size,pv_free

echo
echo "===== PVE THIN POOL DETAILS ====="
lvs -a -o vg_name,lv_name,lv_size,data_percent,metadata_percent,seg_monitor,lv_attr pve
