# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare the test layout of the production and shadow versions
# Changes: none

grep -c '^[[:space:]]*def test_' /opt/ai-defense-manager/tests/test_execution_gateway.py
grep -c '^[[:space:]]*def test_' /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py
diff -u /opt/ai-defense-manager/tests/test_execution_gateway.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py | head -80
