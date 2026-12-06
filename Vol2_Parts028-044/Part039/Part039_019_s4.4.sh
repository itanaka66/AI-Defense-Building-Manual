echo "===== LVM-THIN POOL CAPACITY ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent

echo
echo "===== LXC 109 ROOTFS VOLUME ====="
lvs -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent pve/vm-109-disk-0

echo
echo "===== SNAPSHOT CAPABILITY ====="
pvesm status --storage local-lvm
