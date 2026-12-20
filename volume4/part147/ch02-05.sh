# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 2: Fixing the Shadow
# Section: 2.2 Running the Whole Shadow Test Suite
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: run the whole shadow test suite
# Changes: none (test runs only)
cd /var/tmp/ai-defense-manager-shadow && PYTHONPATH=/var/tmp/ai-defense-manager-shadow:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/pytest -q
