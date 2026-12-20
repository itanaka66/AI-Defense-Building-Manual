# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 2: Creating a Dedicated Key on VM 230
# Section: 2.2 Owner and Permissions of the Private Key
# Run on: VM 230
# Script 3 of chapter 2 in this part

stat -c '%A %a %U:%G %n' /etc/ai-defense-manager/credentials/firewall-executor_ed25519
