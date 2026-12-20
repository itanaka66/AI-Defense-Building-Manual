# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 5: Proxmox Startup Order
# Section: 5.2 Setting the Order
# Run on: pve
# Script 4 of chapter 5 in this part

for id in 220 230; do
  echo "===== VM $id ====="
  qm status "$id"
  qm config "$id" | grep -E '^(onboot|startup):'
done
