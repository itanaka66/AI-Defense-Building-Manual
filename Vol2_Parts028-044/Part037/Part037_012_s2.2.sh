echo "===== LVM THIN POOL STATUS ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent

echo "===== PHYSICAL VOLUME STATUS ====="
pvs
