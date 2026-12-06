# Run on: ai-defense-manager VM
# Run as: root
# Purpose: adapt the Dependency History API test to the new authentication method
# Changes: test file only. The original is backed up

install -o root -g root -m 644 /var/tmp/ai-defense-manager-shadow/tests/test_dependency_history_api.py /opt/ai-defense-manager/tests/test_dependency_history_api.py
