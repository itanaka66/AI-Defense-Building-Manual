# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the syntax and run the new token management tests
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_api_tokens.py || exit 1
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens -v
