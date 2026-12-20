# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 2: APIs, Storage and Exposure
# Section: 2.4 Approval State and Storage
# Run on: VM 230
# Script 4 of chapter 2 in this part

echo "===== VM230: APPROVAL STATE AND PERSISTENCE CONSISTENCY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Analysis proposal schema ---"
nl -ba app/schemas/analysis_proposal.py | sed -n '1,180p'

echo
echo "--- Database schema and save logic ---"
nl -ba app/services/analysis_history.py | sed -n '1,245p'

echo
echo "--- Action schema references ---"
grep -RInE 'ActionProposal|ApprovalStatus|requires_human_approval|proposal_status|approval_decision' app \
  --include='*.py' || true

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_READ=NO"
echo "DATABASE_MODIFIED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
