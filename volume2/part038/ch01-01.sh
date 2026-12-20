# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 1: LVM-thin Capacity
# Section: 1.1 The Thin Pool and Automatic Extension
# Run on: pve
# Script 1 of chapter 1 in this part

echo "===== LVM THIN POOL ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent,seg_monitor

echo "===== PHYSICAL VOLUME ====="
pvs -o pv_name,vg_name,pv_size,pv_free

echo "===== THIN POOL AUTOEXTEND SETTINGS ====="
grep -nE 'thin_pool_autoextend_threshold|thin_pool_autoextend_percent|monitoring' /etc/lvm/lvm.conf
