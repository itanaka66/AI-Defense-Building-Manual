# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 5: Configuration Management
# Section: 5.3 Building It into main.py
# Run on: VM 230 ai-defense-manager (root)
# Script 10 of chapter 5 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/uvicorn app.main:app --app-dir /opt/ai-defense-manager --host 127.0.0.1 --port 8000
