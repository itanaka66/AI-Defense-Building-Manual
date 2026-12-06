# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the Python syntax of the shadow CLI
# Changes: none

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/app/cli/api_tokens.py
