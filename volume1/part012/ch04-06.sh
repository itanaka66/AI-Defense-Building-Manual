# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 4: The Analysis API
# Section: 4.2 Building It into main.py
# Run on: VM 230 ai-defense-manager (root)
# Script 6 of chapter 4 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B -c 'import sys; sys.path.insert(0,"/opt/ai-defense-manager"); from app.main import app; print("APP_IMPORT_OK"); print("ROUTES:", [(r.path, sorted(r.methods or [])) for r in app.routes if hasattr(r,"methods")])'
