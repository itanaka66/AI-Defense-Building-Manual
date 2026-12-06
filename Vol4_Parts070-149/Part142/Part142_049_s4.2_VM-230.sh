# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the expected decide_action calls in the HTTP tests for principals
# Changes: staging file in /var/tmp only

sed -i '/self.proposal_id, "approved", self.token_id,/s/self.token_id,/self.token_id, "approval-operator",/' /var/tmp/test_action_approval_principal.py
