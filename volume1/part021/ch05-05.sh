# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 5: Stopping Password Authentication and Root Login
# Section: 5.2 Backup
# Run on: VM 230
# Script 5 of chapter 5 in this part

diff -r /etc/ssh/sshd_config /root/ssh-config-backup-20261121/sshd_config && diff -r /etc/ssh/sshd_config.d /root/ssh-config-backup-20261121/sshd_config.d && echo "SSH_CONFIG_BACKUP_VERIFY_OK"
