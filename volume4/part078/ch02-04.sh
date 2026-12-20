# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 2: Integration Tests for the Approval API
# Section: 2.3 All Tests
# Run on: VM 230
# Script 4 of chapter 2 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. FULL TEST SUITE ====="
PYTHONDONTWRITEBYTECODE=1 \
PYTHONPATH=/opt/ai-defense-manager \
./venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v

echo
echo "===== 2. TEST FILE COUNT ====="
find tests -maxdepth 1 -type f -name 'test_*.py' | wc -l

echo
echo "===== 3. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
