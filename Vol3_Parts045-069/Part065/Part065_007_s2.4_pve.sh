echo "===== PVE: START VM 240 UBUNTU INSTALLER ====="

echo
echo "--- 1. Confirm VM configuration ---"
qm config 240

echo
echo "--- 2. Start VM 240 ---"
qm start 240
START_STATUS=$?
echo "VM_START_EXIT_STATUS=$START_STATUS"

if [ "$START_STATUS" -ne 0 ]; then
    echo "VM_START=FAILED"
    exit "$START_STATUS"
fi

echo
echo "--- 3. Wait for VM state ---"
sleep 5
qm status 240

echo
echo "--- 4. Verify QEMU process ---"
qm list | awk 'NR == 1 || $1 == 240'

echo
echo "VM_240_STARTED=YES"
echo "OS_INSTALLATION=NOT_STARTED"
echo "EXISTING_VMS_MODIFIED=NO"
