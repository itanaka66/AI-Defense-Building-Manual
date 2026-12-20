# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 3: Rejecting Updates from Old Workers
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY-RELATED TEST FILES ====="
find tests -maxdepth 1 -type f -name '*dependenc*' -printf '%f\n' | sort

echo
echo "===== OUTBOX IMPLEMENTATION ====="
sed -n '1,280p' app/services/notification_outbox.py

echo
echo "===== OUTBOX TESTS ====="
sed -n '1,260p' tests/test_notification_outbox.py

echo
echo "===== OUTBOX INTEGRATION TESTS ====="
sed -n '1,240p' tests/test_notification_outbox_integration.py

echo
echo "===== CURRENT WORKTREE ====="
git status --short 2>&1 | head -60
