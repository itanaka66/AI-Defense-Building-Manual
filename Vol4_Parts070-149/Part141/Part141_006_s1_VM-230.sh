# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check of the recovery API
# Changes: generates a pyc file on the staging side

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/recovery.production.py
