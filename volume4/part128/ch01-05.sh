# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 1: File Protection in the Token CLI
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests run as the ai-defense user)
# Purpose: regression check with all shadow tests
# Changes: none

cd /var/tmp/ai-defense-manager-shadow || exit 1
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
