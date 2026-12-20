# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 5: SSH Settings
# Section: 5.1 Registering the Public Key
# Run on: LXC401
# Script 2 of chapter 5 in this part

stat -c '%A %a %U:%G %n' /var/lib/firewall-executor/.ssh/authorized_keys && ssh-keygen -lf /var/lib/firewall-executor/.ssh/authorized_keys
