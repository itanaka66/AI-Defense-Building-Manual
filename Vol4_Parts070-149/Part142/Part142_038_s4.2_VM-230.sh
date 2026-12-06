# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the decide helper for principals
# Changes: staging file in /var/tmp only

sed -i 's/return decide_action(self.proposal_id, decision, actor, reason)/return decide_action(self.proposal_id, decision, actor, "approval-operator", reason)/' /var/tmp/test_action_approval.principal.py
