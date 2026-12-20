# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 1: How the Tests Are Run
# Section: 1.1 Running One Test File
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the placed Recovery principal test
# Changes: none (uses a test-only temporary DB)

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/python -m pytest -q --tb=short tests/test_recovery_api_principal.py
