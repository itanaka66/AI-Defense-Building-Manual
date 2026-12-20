# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 2: Directories and the Run-As User
# Section: 2.3 Owners and Permissions
# Run on: VM 230 ai-defense-manager (root)
# Script 15 of chapter 2 in this part

find /opt/ai-defense-manager/app -printf '%M %u:%g %p\n' | sort
