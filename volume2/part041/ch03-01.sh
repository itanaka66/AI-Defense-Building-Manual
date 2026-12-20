# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 3: Investigating the Thin Pool
# Section: 3.1 Usage and Automatic Extension Settings
# Run on: pve
# Script 1 of chapter 3 in this part

echo "===== PHYSICAL VOLUMES ====="
pvs -o pv_name,vg_name,pv_size,pv_free

echo
echo "===== VOLUME GROUP ====="
vgs -o vg_name,vg_size,vg_free,pv_count,lv_count pve

echo
echo "===== THIN POOL AND LOGICAL VOLUMES ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent,segtype,devices pve

echo
echo "===== THIN POOL AUTOEXTEND CONFIGURATION ====="
lvmconfig --type current activation/thin_pool_autoextend_threshold
lvmconfig --type current activation/thin_pool_autoextend_percent

echo
echo "===== LVM CONFIGURATION FILE ====="
grep -n -E 'thin_pool_autoextend_threshold|thin_pool_autoextend_percent|thin_pool_autoextend' /etc/lvm/lvm.conf

echo
echo "===== LVM MONITOR SERVICE ====="
systemctl is-enabled lvm2-monitor.service
systemctl is-active lvm2-monitor.service

echo
echo "===== DEVICE MAPPER STATUS ====="
dmsetup status
