# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the indentation of the overlong reason test
# Changes: staging file in /var/tmp only

sed -i '/response = self.post(reason="x" \* 1001)/s/^        /            /' /var/tmp/test_action_approval_principal.py
