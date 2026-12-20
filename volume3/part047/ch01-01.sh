# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 1: VM 230's Network and Services
# Section: 1.1 Address and Listening Ports
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230 IDENTITY ====="
hostname
ip -br -4 addr

echo
echo "===== VM230 ROUTING ====="
ip route

echo
echo "===== VM230 LISTENING PORTS ====="
ss -lnt
