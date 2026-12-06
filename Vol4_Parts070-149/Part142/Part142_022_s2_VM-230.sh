# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check of the shadow integration test
# Changes: none

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/tests/test_approval_integration.py
