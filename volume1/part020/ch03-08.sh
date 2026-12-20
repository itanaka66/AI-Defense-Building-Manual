# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.3 Moving It to a Common Module
# Run on: ai-defense-manager VM 230 (root)
# Script 8 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/event_sanitizer.py app/services/ai_analysis.py app/services/analysis_history.py && echo "PRIVACY_SANITIZER_COMPILE: OK"
