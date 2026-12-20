# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 1: The Regression Test
# Section: 1.3 Adding the Test
# Run on: VM 230
# Script 7 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: add a regression test for the audit log principal ID on the shadow side
# Changes: shadow test file only
sed -i '/^if __name__ == "__main__":/i\
    def test_actor_principal_id_is_saved_in_audit_log(self):\
        decision = DefensePolicyDecision(\
            allowed=False,\
            reason="Policy rejected this action",\
            action_proposal=None,\
        )\
\
        with patch(\
            "app.services.analysis_history._connection",\
            self.connection_context,\
        ):\
            save_analysis(\
                self.request,\
                self.proposal,\
                decision,\
                actor_principal_id="analysis-test-principal",\
            )\
\
        audit = self.rows("audit_logs")[0]\
        self.assertEqual(\
            audit["actor_principal_id"],\
            "analysis-test-principal",\
        )\
\
' /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py
