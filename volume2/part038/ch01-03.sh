# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 1: LVM-thin Capacity
# Section: 1.2 Room to Grow
# Run on: pve
# Script 3 of chapter 1 in this part

echo "===== PVE PHYSICAL DISK ====="
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL

echo "===== PVE PV DETAILS ====="
pvdisplay /dev/nvme0n1p3

echo "===== NVME PARTITION TABLE ====="
parted /dev/nvme0n1 unit GiB print free
