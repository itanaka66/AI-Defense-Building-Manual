# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 3: Improving the AI Analysis Service
# Section: 3.3 ai_analysis.py (Improved Version)
# Run on: VM 230 ai-defense-manager (root)
# Script 8 of chapter 3 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B -c 'import sys; sys.path.insert(0,"/opt/ai-defense-manager"); from app.services.ai_analysis import analyze_events, MODEL_NAME; print("IMPORT_OK", MODEL_NAME)'
