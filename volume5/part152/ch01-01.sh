# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 152 — Chapter 1: All Tests on VM 230
# Section: 1.2 Running All Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/pytest -q tests/
