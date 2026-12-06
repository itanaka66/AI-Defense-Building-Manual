# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-check the root-only API token file security tests
# Changes: none

cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_token_file_security -v
