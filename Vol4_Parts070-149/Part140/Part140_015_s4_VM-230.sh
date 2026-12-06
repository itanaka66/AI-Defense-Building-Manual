# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check of the 3 files applied to production
# Changes: only py_compile cache. No change to DB or services

/opt/ai-defense-manager/venv/bin/python -m py_compile /opt/ai-defense-manager/app/services/execution_gateway.py /opt/ai-defense-manager/app/services/execution_verification.py /opt/ai-defense-manager/app/services/analysis_history.py
