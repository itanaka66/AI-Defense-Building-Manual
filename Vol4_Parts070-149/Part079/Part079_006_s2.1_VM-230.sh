cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION GATEWAY: COMPLETE SOURCE ====="
nl -ba app/services/execution_gateway.py | sed -n '1,340p'

echo
echo "===== APPROVAL API: COMPLETE SOURCE ====="
nl -ba app/api/approvals.py | sed -n '1,260p'

echo
echo "===== ACTION PROPOSAL CREATION AND PERSISTENCE ====="
grep -R -n -A35 -B15 -E \
  'action_proposals|action_approvals|ActionProposal\(' \
  app --include='*.py' --exclude-dir='__pycache__' | head -300
