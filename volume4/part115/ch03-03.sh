# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 3: Preparing a Patch for Production
# Section: 3.2 Checking That It Can Be Applied
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the expected diff after applying the patch
# Changes: none (not applied; diff display only)

patch --dry-run --verbose -p1 \
  -d /opt/ai-defense-manager \
  < /var/tmp/ai-defense-action-type.patch
