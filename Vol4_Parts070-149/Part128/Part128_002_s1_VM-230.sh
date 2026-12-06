# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the file protection tests to the shadow
# Changes: one test file added to the shadow

cd /var/tmp/ai-defense-manager-shadow || exit 1
cp /var/tmp/test_api_token_file_security.py tests/test_api_token_file_security.py
cmp /var/tmp/test_api_token_file_security.py tests/test_api_token_file_security.py
