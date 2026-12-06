# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check of the production execution gateway
# Changes: none (syntax check by py_compile only)

/opt/ai-defense-manager/venv/bin/python -m py_compile /opt/ai-defense-manager/app/services/execution_gateway.py
