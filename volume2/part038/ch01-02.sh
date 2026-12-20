# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 1: LVM-thin Capacity
# Section: 1.1 The Thin Pool and Automatic Extension
# Run on: pve
# Script 2 of chapter 1 in this part

echo "===== LVM MONITOR SERVICE ====="
systemctl is-active lvm2-monitor
systemctl status lvm2-monitor --no-pager -l

echo "===== DMEVENTD PROCESS ====="
pgrep -a dmeventd

echo "===== EFFECTIVE AUTOEXTEND SETTINGS ====="
lvmconfig --type current activation/thin_pool_autoextend_threshold
lvmconfig --type current activation/thin_pool_autoextend_percent
lvmconfig --type current activation/monitoring

echo "===== PVE DATA POOL ====="
lvs -o vg_name,lv_name,lv_size,data_percent,metadata_percent,seg_monitor pve/data
vgs -o vg_name,vg_size,vg_free pve
