# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 2: Creating VM 240 for Verification
# Section: 2.1 Resources and the ISO
# Run on: pve
# Script 2 of chapter 2 in this part

echo "===== PVE: READ-ONLY VERIFICATION VM PREREQUISITES ====="

echo
echo "--- 1. Available ISO images in local storage ---"
pvesm list local --content iso

echo
echo "--- 2. Available ISO images in ubuntu storage ---"
pvesm list ubuntu --content iso

echo
echo "--- 3. ISO files in local ISO directory ---"
if [ -d /var/lib/vz/template/iso ]; then
    ls -lh /var/lib/vz/template/iso/
else
    echo "LOCAL_ISO_DIRECTORY_NOT_FOUND"
fi

echo
echo "--- 4. Registered QEMU VM configuration IDs ---"
find /etc/pve/qemu-server -maxdepth 1 -type f \
  -name '*.conf' -printf '%f\n' | sort -V

echo
echo "--- 5. Proxmox suggested next VMID ---"
pvesh get /cluster/nextid

echo
echo "--- 6. Network bridge status (read-only) ---"
ip -brief address show vmbr0
ip -brief link show vmbr0

echo
echo "VM_CONFIGURATION_MODIFIED=NO"
echo "STORAGE_MODIFIED=NO"
echo "NETWORK_MODIFIED=NO"
