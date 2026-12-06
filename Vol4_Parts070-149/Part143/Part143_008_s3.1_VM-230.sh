# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference in the Dependency History API authentication fixture
# Changes: none

diff -u /opt/ai-defense-manager/tests/test_dependency_history_api.py /var/tmp/ai-defense-manager-shadow/tests/test_dependency_history_api.py
