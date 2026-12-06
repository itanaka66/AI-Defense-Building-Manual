# Run on: ai-defense-manager VM
# Run as: root
# Purpose: integrated regression check of API authentication and token management
# Changes: none (tests only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth \
  tests.test_api_tokens -v
