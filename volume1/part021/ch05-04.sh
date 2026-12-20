# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 5: Stopping Password Authentication and Root Login
# Section: 5.2 Backup
# Run on: VM 230
# Script 4 of chapter 5 in this part

install -d -o root -g root -m 700 /root/ssh-config-backup-20261121 && cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.d /root/ssh-config-backup-20261121/
