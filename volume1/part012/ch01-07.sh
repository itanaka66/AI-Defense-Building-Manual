# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 1: Creating the AI Analysis Service
# Section: 1.2 ai_analysis.py (First Version)
# Run on: VM 230 ai-defense-manager (root)
# Script 7 of chapter 1 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B -c "import sys; sys.path.insert(0, '/opt/ai-defense-manager'); from app.services.ai_analysis import analyze_events, AIAnalysisError, MODEL_NAME; print('AI_ANALYSIS_IMPORT_OK'); print('MODEL:', MODEL_NAME)"
