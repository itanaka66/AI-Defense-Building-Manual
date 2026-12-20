# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 2: Building It
# Section: 2.4 Checking Git
# Run on: VM 230
# Script 5 of chapter 2 in this part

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
