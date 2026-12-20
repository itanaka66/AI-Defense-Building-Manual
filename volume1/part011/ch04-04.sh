# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 4: A Minimal API
# Section: 4.1 main.py
# Run on: VM 230 ai-defense-manager (root)
# Script 4 of chapter 4 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c "import sys; sys.path.insert(0, '/opt/ai-defense-manager'); from app.main import app; print('APP_IMPORT_OK:', app.title, app.version)"
