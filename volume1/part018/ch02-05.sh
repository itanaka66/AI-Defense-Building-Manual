# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 2: A Service That Saves the History
# Section: 2.3 Closing Connections Reliably
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/analysis_history.py && grep -nE '^(import|from contextlib|def _connection|def initialize_database|def save_analysis)|with _connection' app/services/analysis_history.py
