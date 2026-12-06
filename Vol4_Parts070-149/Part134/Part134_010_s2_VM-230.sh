# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the Python syntax of the fixed analysis_history.py
# Changes: none

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
