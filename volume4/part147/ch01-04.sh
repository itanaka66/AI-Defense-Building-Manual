# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 1: The Regression Test
# Section: 1.2 Running the Shadow Tests
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: rerun the shadow analysis history test
# Changes: none (test runs only)
cd /var/tmp/ai-defense-manager-shadow && PYTHONPATH=/var/tmp/ai-defense-manager-shadow:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/pytest -q tests/test_analysis_history_policy.py
