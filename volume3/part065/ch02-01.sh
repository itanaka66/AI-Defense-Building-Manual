# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 2: Creating VM 240 for Verification
# Section: 2.1 Resources and the ISO
# Run on: pve
# Script 1 of chapter 2 in this part

echo "===== PVE: READ-ONLY RESOURCE AND VM INVENTORY ====="

echo
echo "--- 1. Host identity and system version ---"
hostname
pveversion
uname -r

echo
echo "--- 2. Host CPU and memory ---"
nproc
free -h
uptime

echo
echo "--- 3. Existing virtual machines ---"
qm list

echo
echo "--- 4. VM resource configuration (read-only) ---"
for VMID in $(qm list | awk 'NR > 1 {print $1}'); do
    echo
    echo "### VM $VMID"
    qm config "$VMID" |
      grep -E '^(name|memory|cores|sockets|cpu|numa|ostype|bios|machine|scsi[0-9]+|virtio[0-9]+|sata[0-9]+|ide[0-9]+|boot):'
done

echo
echo "--- 5. Proxmox storage status ---"
pvesm status

echo
echo "--- 6. LVM logical volumes ---"
lvs --units g -o lv_name,vg_name,lv_size,lv_attr,data_percent,metadata_percent

echo
echo "--- 7. Filesystem capacity ---"
df -hT

echo
echo "--- 8. Storage mount points ---"
findmnt -o TARGET,SOURCE,FSTYPE,OPTIONS / /var/lib/vz

echo
echo "READ_ONLY_INVENTORY=COMPLETED"
echo "VM_CONFIGURATION_MODIFIED=NO"
echo "STORAGE_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
