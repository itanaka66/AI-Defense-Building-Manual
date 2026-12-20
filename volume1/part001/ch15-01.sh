# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.1 Checking the Container
# Run on: inside LXC 105 (root@lxc-grafana)
# Script 1 of chapter 15 in this part

echo "===== OS ====="
cat /etc/os-release

echo "===== MEMORY ====="
free -h

echo "===== CPU ====="
nproc

echo "===== IP ====="
ip -br addr
