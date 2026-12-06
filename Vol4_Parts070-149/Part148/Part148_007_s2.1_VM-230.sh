# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: syntax check of the shadow AI analysis service
# Changes: syntax check only
/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/app/services/ai_analysis.py
