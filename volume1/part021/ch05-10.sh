# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 5: Stopping Password Authentication and Root Login
# Section: 5.4 Applying
# Run on: VM 230
# Script 10 of chapter 5 in this part

systemctl is-active ssh.service && systemctl status ssh.service --no-pager -l
