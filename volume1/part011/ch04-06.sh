# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 4: A Minimal API
# Section: 4.2 Starting and Checking
# Run on: VM 230 ai-defense-manager (root)
# Script 6 of chapter 4 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/uvicorn app.main:app --app-dir /opt/ai-defense-manager --host 127.0.0.1 --port 8000
