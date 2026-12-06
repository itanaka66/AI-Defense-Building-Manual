# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check that existing tests are kept and what is added or removed
# Changes: none

diff -u <(grep -E '^[[:space:]]+def test_' /opt/ai-defense-manager/tests/test_execution_gateway.py) <(grep -E '^[[:space:]]+def test_' /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py)
