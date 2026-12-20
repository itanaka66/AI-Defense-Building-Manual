# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 2: Creating VM 240 for Verification
# Section: 2.2 Is VMID 240 Free?
# Run on: pve
# Script 3 of chapter 2 in this part

echo "===== PVE: VMID 240 COLLISION PREFLIGHT ====="

echo
echo "--- 1. QEMU VMID 240 ---"
if [ -f /etc/pve/qemu-server/240.conf ]; then
    echo "QEMU_VMID_240=IN_USE"
    qm config 240
else
    echo "QEMU_VMID_240=NOT_REGISTERED"
fi

echo
echo "--- 2. LXC CTID 240 ---"
if [ -f /etc/pve/lxc/240.conf ]; then
    echo "LXC_CTID_240=IN_USE"
    pct config 240
else
    echo "LXC_CTID_240=NOT_REGISTERED"
fi

echo
echo "--- 3. Existing VM and container list matches ---"
qm list | awk '$1 == 240'
pct list | awk '$1 == 240'

echo
echo "--- 4. Required storage status ---"
pvesm status --storage local-lvm
pvesm status --storage local

echo
echo "VMID_240_PREFLIGHT=COMPLETED"
echo "VM_CREATED=NO"
echo "STORAGE_MODIFIED=NO"
