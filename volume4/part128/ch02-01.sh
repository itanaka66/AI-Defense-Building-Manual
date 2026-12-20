# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 2: The Dependency History API
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: port the dependency history API tests for the shadow
# Changes: one test file added to the shadow

cd /var/tmp/ai-defense-manager-shadow || exit 1
cp /opt/ai-defense-manager/tests/test_dependency_history_api.py tests/test_dependency_history_api.py
sed -i 's/Bearer test-token/Bearer 0123456789abcdef0123456789abcdef.secret/' tests/test_dependency_history_api.py
