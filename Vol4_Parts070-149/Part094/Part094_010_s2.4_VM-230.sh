cd /opt/ai-defense-manager

echo "===== GIT STATUS ====="
git status --short

echo
echo "===== DIFF CHECK ====="
git diff --check

echo
echo "===== DIFF STAT ====="
git diff --stat

echo
echo "===== NEW FILES ====="
ls -l \
  app/agents/security_report.py \
  app/schemas/security_report.py \
  tests/test_security_report_agent.py
