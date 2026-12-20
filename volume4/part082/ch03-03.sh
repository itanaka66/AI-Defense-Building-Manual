# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 3: CLI Tests
# Section: 3.3 All Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. COMPILE CHECK ====="
venv/bin/python -m compileall -q app tests
echo "COMPILE_EXIT=$?"

echo
echo "===== 2. FULL TEST SUITE ====="
venv/bin/python -m unittest discover -s tests -v
TEST_EXIT=$?
echo "FULL_TEST_EXIT=$TEST_EXIT"

echo
echo "===== 3. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

exit "$TEST_EXIT"
