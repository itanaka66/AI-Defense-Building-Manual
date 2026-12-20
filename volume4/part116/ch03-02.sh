# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 116 — Chapter 3: API Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check by all shadow tests
# Changes: none (test DB and temporary area only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -v
