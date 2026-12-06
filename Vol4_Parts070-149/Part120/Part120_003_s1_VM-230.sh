# Run on: ai-defense-manager VM
# Run as: root
# Purpose: service regression check after adding the old API compatibility tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens -v
