# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: add the audit log principal ID column to the shadow test DB
# Changes: shadow test file only
sed -i '/ALTER TABLE analysis_runs ADD COLUMN actor_principal_id TEXT/a\        self.connection.execute("ALTER TABLE audit_logs ADD COLUMN actor_principal_id TEXT")' /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py
