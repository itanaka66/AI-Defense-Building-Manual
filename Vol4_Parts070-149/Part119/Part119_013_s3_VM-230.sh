# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run all of the shadow's API token service tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens -v
