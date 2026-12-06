echo "===== LVM THIN POOL ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent,seg_monitor

echo "===== PHYSICAL VOLUME ====="
pvs -o pv_name,vg_name,pv_size,pv_free

echo "===== THIN POOL AUTOEXTEND SETTINGS ====="
grep -nE 'thin_pool_autoextend_threshold|thin_pool_autoextend_percent|monitoring' /etc/lvm/lvm.conf
