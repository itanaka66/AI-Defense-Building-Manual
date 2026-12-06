# Run on: ai-defense-manager VM
# Run as: root
# Purpose: root-only tests on API token file permissions and protection
# Changes: none

cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_token_file_security -v
