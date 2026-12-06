# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check DB isolation of the dependency history tests
# Changes: none

sed -n '1,155p' /opt/ai-defense-manager/tests/test_dependency_history.py
