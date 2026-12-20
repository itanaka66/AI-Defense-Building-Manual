# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 3: The Transfer-Only Account
# Section: 3.5 Permissions of the Public Key File
# Run on: VM 220
# Script 16 of chapter 3 in this part

chown root:ai-defense-transfer /etc/ssh/authorized_keys/ai-defense-transfer && chmod 640 /etc/ssh/authorized_keys/ai-defense-transfer && stat -c '%A %U:%G %n' /etc/ssh/authorized_keys/ai-defense-transfer
