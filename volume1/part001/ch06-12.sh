# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 6: Initial OS Setup
# Section: 6.5 Updating the OS
# Run on: security-core VM 220 (root)
# Script 12 of chapter 6 in this part

uptime
free -h
df -h /
ip -br addr
ip route
systemctl is-active systemd-timesyncd
systemctl is-active qemu-guest-agent
