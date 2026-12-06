# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the Python syntax of the fixed production file
# Changes: syntax check only (pycache may be generated)
 /opt/ai-defense-manager/venv/bin/python -m py_compile /opt/ai-defense-manager/app/services/analysis_history.py
