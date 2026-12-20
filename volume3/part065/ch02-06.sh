# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 2: Creating VM 240 for Verification
# Section: 2.5 Checking After Installation
# Run on: VM 240
# Script 6 of chapter 2 in this part

echo "===== VM240: UBUNTU INSTALLATION VERIFICATION ====="

echo
echo "--- 1. Host identity ---"
hostname
id

echo
echo "--- 2. OS version ---"
cat /etc/os-release

echo
echo "--- 3. systemd and journalctl versions ---"
systemd --version | head -n 3
journalctl --version

echo
echo "--- 4. Network configuration ---"
ip -brief address
ip route

echo
echo "--- 5. SSH service status ---"
systemctl is-active ssh
systemctl is-enabled ssh

echo
echo "--- 6. Disk and filesystem ---"
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
df -h /

echo
echo "--- 7. journal verification option ---"
journalctl --help | grep -E -- '--verify|--verify-key'

echo
echo "INSTALLATION_VERIFICATION=COMPLETED"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
