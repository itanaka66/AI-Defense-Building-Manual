# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 2: Creating VM 240 for Verification
# Section: 2.3 Creating VM 240
# Run on: pve
# Script 4 of chapter 2 in this part

echo "===== PVE: CREATE FSS VERIFICATION VM 240 ====="

echo
echo "--- 1. Create VM 240 ---"
qm create 240 \
  --name fss-verification \
  --ostype l26 \
  --machine q35 \
  --cpu host \
  --cores 2 \
  --memory 4096 \
  --scsihw virtio-scsi-single \
  --scsi0 local-lvm:32,discard=on,iothread=1 \
  --ide2 local:iso/ubuntu-24.04.5-live-server-amd64.iso,media=cdrom \
  --boot 'order=scsi0;ide2' \
  --net0 virtio,bridge=vmbr0

CREATE_STATUS=$?
echo "VM_CREATE_EXIT_STATUS=$CREATE_STATUS"

if [ "$CREATE_STATUS" -ne 0 ]; then
    echo "VM_CREATE=FAILED"
    exit "$CREATE_STATUS"
fi

echo
echo "--- 2. Verify VM configuration ---"
qm config 240

echo
echo "--- 3. Verify VM registration ---"
qm list | awk 'NR == 1 || $1 == 240'

echo
echo "--- 4. Verify VM state ---"
qm status 240

echo
echo "VM_240_CREATE=COMPLETED"
echo "OS_INSTALLED=NO"
echo "VM_STARTED=NO"
echo "EXISTING_VMS_MODIFIED=NO"
