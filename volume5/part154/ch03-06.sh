# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 154 — Chapter 3: The Production Table and Related Settings
# Section: 3.4 Permissions of the State Directory
# Run on: LXC401
# Script 6 of chapter 3 in this part

stat -c '%A %a %U:%G %n' /var/lib/firewall-executor /var/lib/firewall-executor/.ssh
