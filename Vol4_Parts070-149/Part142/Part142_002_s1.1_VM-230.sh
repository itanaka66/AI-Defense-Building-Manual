# Run on: ai-defense-manager VM
# Run as: root
# Purpose: list the related test files
# Changes: none

find /opt/ai-defense-manager/tests -maxdepth 1 -type f -name 'test_*.py' -printf '%f\n' | sort
