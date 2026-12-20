# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.7 Tests for Masking
# Run on: ai-defense-manager VM 230 (root)
# Script 13 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/wazuh_relay.py app/services/ai_analysis.py && echo "PYTHON_COMPILE: OK"
