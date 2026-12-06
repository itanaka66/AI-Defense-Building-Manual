# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check syntax and behavior of the fixed unit tests
# Changes: none (runs the staging file)

/var/tmp/aidm-test-venv/bin/python -m py_compile /var/tmp/test_action_approval.principal.py && cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages:/var/tmp python -m pytest -q /var/tmp/test_action_approval.principal.py
