# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 1: The Current Implementation and Tests
# Section: 1.3 The Overall Structure and All Tests
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
./venv/bin/python -m unittest discover -s tests -p 'test_*.py' 2>&1 \
  | tail -35

echo
echo "===== TEST RUN COMPLETE ====="
