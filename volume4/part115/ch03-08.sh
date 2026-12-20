# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 3: Preparing a Patch for Production
# Section: 3.3 Shadow Tests and Records
# Run on: VM 230
# Script 8 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the full shadow test suite
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests \
  -v
