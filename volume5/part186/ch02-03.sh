# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 186 — Chapter 2: The End-to-End Test
# Section: 2.2 Running It
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && .test-venv/bin/python -m pytest -q tests/test_analysis_approval_authorization_e2e.py -vv
