# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 3: Investigating What to Back Up
# Section: 3.2 Disk Configuration
# Run on: pve
# Script 3 of chapter 3 in this part

echo "===== VM 101 BACKUP SETTINGS ====="
qm config 101

echo "===== VM 220 BACKUP SETTINGS ====="
qm config 220

echo "===== VM 230 BACKUP SETTINGS ====="
qm config 230

echo "===== POSTGRESQL LXC 109 ====="
pct config 109

echo "===== NVIDIA LXC 208 ====="
pct config 208

echo "===== OLLAMA LXC 209 ====="
pct config 209

echo "===== NVIDIA HOST DIRECTORY ====="
ls -ld /opt/nvidia-lxc-570
du -sh /opt/nvidia-lxc-570 2>/dev/null
