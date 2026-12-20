# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 1: The Current Implementation and Tests
# Section: 1.1 Reviewing the Implementation
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== SOURCE CHANGE STATUS ====="
git status --short 2>/dev/null || echo "Git status unavailable"

echo
echo "===== ANALYSIS HISTORY / POLICY IMPLEMENTATION ====="
rg -n -C 2 \
  'def save_analysis|policy_decision|ActionProposal|NO_ACTION|not_required|rejected' \
  app tests 2>/dev/null | head -65

echo
echo "===== RELEVANT SOURCE FILES ====="
find app tests -maxdepth 4 -type f \
  \( -iname '*analysis*' -o -iname '*wazuh*' -o -iname '*policy*' -o -iname '*schema*' \) \
  -printf '%p\n' 2>/dev/null | head -45

echo
echo "===== INSPECTION COMPLETE ====="
