# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 7: Checking Time Synchronization
# Section: 7.3 The Proxmox Host
# Run on: Proxmox host pve (root)
# Script 4 of chapter 7 in this part

echo "=== CHRONY TRACKING ==="
chronyc tracking

echo
echo "=== CHRONY SOURCES ==="
chronyc sources -v
