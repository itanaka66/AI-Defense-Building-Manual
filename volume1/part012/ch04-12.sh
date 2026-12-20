# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 4: The Analysis API
# Section: 4.3 Restarting Uvicorn
# Run on: VM 230 ai-defense-manager (root)
# Script 12 of chapter 4 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/uvicorn app.main:app --app-dir /opt/ai-defense-manager --host 127.0.0.1 --port 8000
