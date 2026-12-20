# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 3: Investigating What to Back Up
# Section: 3.3 Space Actually Used
# Run on: pve
# Script 4 of chapter 3 in this part

echo "===== QEMU GUEST AGENT STATUS ====="
for id in 101 220 230; do
  echo
  echo "--- VM $id ---"
  if qm agent "$id" ping 2>/dev/null; then
    echo "--- FILESYSTEM USAGE ---"
    qm agent "$id" get-fsinfo
  else
    echo "GUEST_AGENT_UNAVAILABLE"
  fi
done

echo
echo "===== RUNNING LXC ROOT FILESYSTEM USAGE ====="
for id in 103 105 109 111 129 134 200 350; do
  echo
  echo "--- LXC $id ---"
  pct exec "$id" -- df -hP /
done

echo
echo "===== NVIDIA HOST DIRECTORY MOUNT ====="
findmnt -T /opt/nvidia-lxc-570 -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== VZDUMP AVAILABLE OPTIONS ====="
vzdump --help
