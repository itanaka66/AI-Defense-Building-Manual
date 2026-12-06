# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: syntax check of the production AI analysis service
# Changes: syntax check only
/opt/ai-defense-manager/venv/bin/python -m py_compile /opt/ai-defense-manager/app/services/ai_analysis.py
