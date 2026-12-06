# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run and check the 4 API token management tests
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens -v
