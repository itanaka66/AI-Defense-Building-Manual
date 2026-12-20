# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 5: Creating the Production DB
# Section: 5.2 DB File Permissions
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 5 in this part

chmod 600 /opt/ai-defense-manager/data/ai-defense.db && stat -c '%A %a %U:%G %n' /opt/ai-defense-manager/data/ai-defense.db && ls -la /opt/ai-defense-manager/data/
