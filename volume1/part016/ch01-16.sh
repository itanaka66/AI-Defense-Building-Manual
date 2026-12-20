# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 1: Checking the Current Application
# Section: 1.5 Users and Permissions
# Run on: ai-defense-manager VM 230 (root)
# Script 16 of chapter 1 in this part

id ai-defense && stat -c '%A %U:%G %n' /opt/ai-defense-manager /opt/ai-defense-manager/app /opt/ai-defense-manager/venv /opt/ai-defense-manager/data /opt/ai-defense-manager/logs /etc/ai-defense-manager/credentials
