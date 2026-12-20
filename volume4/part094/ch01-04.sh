# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 1: Checking the Current Design
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== WAZUH API RESPONSE CONTRACT ====="
sed -n '1,300p' app/api/wazuh.py

echo
echo "===== WAZUH SCHEMAS ====="
sed -n '1,260p' app/schemas/wazuh.py

echo
echo "===== SECURITY EVENT SCHEMA ====="
sed -n '1,260p' app/schemas/security_event.py

echo
echo "===== RESPONSE MODEL REFERENCES ====="
grep -RIn "SecurityAnalysisResponse\\|SecurityAnalysisResult" \
  app tests --include='*.py' 2>/dev/null

echo
echo "===== GIT WORKTREE ====="
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git status --short
else
  echo "GIT_WORKTREE_NOT_AVAILABLE"
fi
