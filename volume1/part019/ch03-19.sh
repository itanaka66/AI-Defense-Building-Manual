# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.10 Checking the Diff and Applying
# Run on: ai-defense-manager VM 230 (root)
# Script 19 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/wazuh_relay.py app/services/ai_analysis.py && echo "FINAL_COMPILE: OK"
