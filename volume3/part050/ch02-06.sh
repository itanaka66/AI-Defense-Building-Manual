# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 2: Fixing VM 230's Address
# Section: 2.5 Applying with netplan try
# Run on: VM 230 (console)
# Script 6 of chapter 2 in this part

echo "===== VM230: STATIC IPv4 APPLY WITH ROLLBACK ====="

echo
echo "--- Confirm current and target configuration ---"
ip -br address show enp6s18
cat /etc/netplan/50-cloud-init.yaml

echo
echo "--- Apply using netplan try ---"
netplan try --timeout 120

echo
echo "--- Apply command exit status ---"
echo "NETPLAN_TRY_EXIT=$?"

echo
echo "--- Current IPv4 address ---"
ip -4 address show dev enp6s18

echo
echo "--- Default route ---"
ip -4 route show default

echo
echo "CHECK_API_AFTER_NETWORK_CHANGE=REQUIRED"
