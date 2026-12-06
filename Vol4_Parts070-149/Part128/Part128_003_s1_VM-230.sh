# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-verify the 5 tests added to the shadow
# Changes: none

cd /var/tmp/ai-defense-manager-shadow || exit 1
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_token_file_security -v
