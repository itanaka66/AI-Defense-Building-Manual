# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare the test items of the production and shadow versions
# Changes: none

grep -n '^    def test_' /opt/ai-defense-manager/tests/test_api_tokens.py /var/tmp/ai-defense-manager-shadow/tests/test_api_tokens.py
