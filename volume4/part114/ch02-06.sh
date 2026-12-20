# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 2: Tests
# Section: 2.2 Running the Tests
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the 7 dry-run API tests
# Changes: none (test runs only, using a temporary test DB)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest -v tests.test_dry_run_api
