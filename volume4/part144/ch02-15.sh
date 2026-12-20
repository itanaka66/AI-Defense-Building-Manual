# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 2: The Analysis API and Wazuh API Tests
# Section: 2.5 The Whole Production Test Suite
# Run on: VM 230
# Script 15 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: final re-verification of the whole test suite
# Changes: none

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/python -m pytest -q --tb=short --maxfail=10 tests
