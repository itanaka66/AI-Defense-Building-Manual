# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 80 — Chapter 2: Timeouts
# Section: 2.1 Design
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION STATE SCHEMA ====="
sed -n '1,115p' app/services/execution_gateway.py

echo
echo "===== 2. EXECUTION STATE TRANSITIONS ====="
sed -n '180,490p' app/services/execution_gateway.py

echo
echo "===== 3. TIMEOUT / RECOVERY REFERENCES ====="
grep -RInE 'timeout|timed_out|recovery_required|heartbeat|lease|claimed_at|started_at|completed_at' \
  app tests --include='*.py' | head -250

echo
echo "===== 4. EXECUTION TEST CLASS LAYOUT ====="
grep -nE '^class |^    def test_' tests/test_execution_gateway.py
