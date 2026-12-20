# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 2: Tests
# Section: 2.2 Running the Tests
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run all tests of the shadow environment
# Changes: none (test runs only, using a test DB)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
