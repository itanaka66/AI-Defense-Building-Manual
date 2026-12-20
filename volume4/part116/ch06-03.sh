# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 116 — Chapter 6: Verification Input
# Section: 6.2 Evidence References
# Run on: VM 230
# Script 3 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: final regression check with all shadow tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
