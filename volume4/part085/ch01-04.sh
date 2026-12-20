# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 1: The Current Implementation and Tests
# Section: 1.2 Testing with the Correct Python
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== POLICY / HISTORY / ORCHESTRATOR TESTS ====="
./venv/bin/python -m unittest -v \
  tests.test_analysis_history_policy \
  tests.test_security_analysis_orchestrator

echo
echo "===== TEST RUN COMPLETE ====="
