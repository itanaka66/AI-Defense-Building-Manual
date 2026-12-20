# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 5: Creating the Production DB
# Section: 5.1 Initialization
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 5 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python -c 'from app.services.analysis_history import initialize_database; initialize_database(); print("SQLITE_INITIALIZATION: OK")'
