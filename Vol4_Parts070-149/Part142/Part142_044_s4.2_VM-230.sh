# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the SQL definition and Python syntax
# Changes: none

sed -n '34,46p' /var/tmp/test_action_approval_principal.py && /var/tmp/aidm-test-venv/bin/python -m py_compile /var/tmp/test_action_approval_principal.py
