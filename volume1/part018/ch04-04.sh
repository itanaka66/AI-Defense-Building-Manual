# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 4: Allowing Writes in systemd
# Section: 4.2 Permissions of the Storage Location
# Run on: ai-defense-manager VM 230 (root)
# Script 4 of chapter 4 in this part

stat -c '%A %a %U:%G %n' /opt/ai-defense-manager/data
