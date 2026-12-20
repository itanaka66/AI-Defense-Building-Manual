# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 5: Confirming That the Rules Survive a Reboot
# Section: 5.2 Rebooting LXC401
# Run on: PVE host
# Script 4 of chapter 5 in this part

pct exec 401 -- sh -c 'systemctl is-active nftables; systemctl is-enabled nftables'
