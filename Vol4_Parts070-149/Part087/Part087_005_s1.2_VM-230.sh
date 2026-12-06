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
