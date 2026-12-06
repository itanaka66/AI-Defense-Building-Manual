# Run on: ai-defense-manager VM
# Run as: root
# Purpose: place the verified shadow test in the production tests
# Changes: test_execution_gateway.py only

install -o root -g root -m 644 /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py /opt/ai-defense-manager/tests/test_execution_gateway.py
