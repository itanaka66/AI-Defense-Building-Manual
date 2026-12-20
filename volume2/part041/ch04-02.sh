# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 4: Restoring to CTID 310
# Section: 4.2 Restoring
# Run on: pve
# Script 2 of chapter 4 in this part

echo "===== RESTORE LXC 109 TO TEST CTID 310 ====="
pct restore 310 \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  --storage local-lvm \
  --net0 name=eth0,bridge=vmbr0,link_down=1,ip=manual,ip6=manual \
  --onboot 0 \
  --start 0 \
  --unique 1

RESTORE_EXIT=$?
echo
echo "RESTORE_EXIT=$RESTORE_EXIT"

if [ "$RESTORE_EXIT" -eq 0 ]; then
  echo
  echo "===== RESTORED CONTAINER CONFIGURATION ====="
  pct config 310

  echo
  echo "===== RESTORED CONTAINER STATUS ====="
  pct status 310
fi
