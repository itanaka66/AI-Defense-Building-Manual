# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 1: The History and Detection Module
# Section: 1.2 Building and Testing It
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== GIT WORKTREE ====="
git status --short 2>/dev/null || echo "GIT_STATUS_UNAVAILABLE"

echo
echo "===== API DEPENDENCY TESTS ====="
sed -n '1,240p' tests/test_wazuh_api_edges.py

echo
echo "===== API TOKEN TEST DB SETUP ====="
sed -n '1,100p' tests/test_api_tokens.py

echo
echo "===== PROJECT TEST CONFIG ====="
ls -1 pyproject.toml pytest.ini setup.cfg tox.ini 2>/dev/null

echo
echo "===== DATABASE FILE ACCESS MODE ====="
stat -c 'mode=%a owner=%U group=%G size=%s' \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== PREPARATION CHECK COMPLETE ====="
