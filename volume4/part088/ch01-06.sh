# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 1: The Current Design
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== GIT WORKTREE STATUS ====="
git status --short 2>&1 | head -40

echo
echo "===== DEPENDENCY HISTORY MODULE HEADER ====="
sed -n '1,65p' app/services/dependency_history.py

echo
echo "===== DEPENDENCY HISTORY MODULE REMAINDER ====="
sed -n '150,320p' app/services/dependency_history.py

echo
echo "===== EXISTING OUTBOX / RETRY REFERENCES ====="
grep -R -n -E 'outbox|idempotency|next_attempt_at|retry_after|notification' \
  app tests --include='*.py' | head -80

echo
echo "===== PYTEST VERSION ====="
/opt/ai-defense-manager/venv/bin/python -m pytest --version
