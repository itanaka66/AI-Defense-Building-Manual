# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 3: Investigating the Thin Pool
# Section: 3.2 Is There Capacity to Add?
# Run on: pve
# Script 2 of chapter 3 in this part

echo "===== NVME DISK LAYOUT ====="
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS /dev/nvme0n1

echo
echo "===== PARTITION FREE SPACE ====="
parted -s /dev/nvme0n1 unit GiB print free

echo
echo "===== PVE PHYSICAL VOLUME ====="
pvs --units g -o pv_name,pv_size,pv_free,pv_pe_count,pv_pe_alloc_count /dev/nvme0n1p3

echo
echo "===== PVE THIN POOL ====="
lvs --units g -o lv_name,lv_size,data_percent,metadata_percent,seg_monitor,lv_attr pve/data

echo
echo "===== LVM DEFAULT AUTOEXTEND VALUES ====="
lvmconfig --type default activation/thin_pool_autoextend_threshold
lvmconfig --type default activation/thin_pool_autoextend_percent

echo
echo "===== LVM MONITOR PROCESS ====="
pgrep -a dmeventd
