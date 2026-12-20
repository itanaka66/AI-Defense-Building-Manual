# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 4: Restoring to CTID 310
# Section: 4.3 Cutting Off the Network
# Run on: pve
# Script 3 of chapter 4 in this part

echo "===== DISABLE TEST CONTAINER NETWORK ====="
pct set 310 --net0 name=eth0,bridge=vmbr0,link_down=1,ip=manual,ip6=manual

echo
echo "===== VERIFY NETWORK CONFIGURATION ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'

echo
echo "===== VERIFY CONTAINER IS STOPPED ====="
pct status 310
