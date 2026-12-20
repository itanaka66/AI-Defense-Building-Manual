# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 10 — Chapter 3: OS Updates and Initial Checks
# Section: 3.1 Updating Packages
# Run on: VM 230 ai-defense-manager (root)
# Script 5 of chapter 3 in this part

if [ -f /var/run/reboot-required ]; then cat /var/run/reboot-required; else echo "REBOOT_NOT_REQUIRED"; fi
