# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 108 — Chapter 1: Recovery
# Section: 1.3 Tests
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_gateway.py
# Purpose: add principal independence tests for recovery processing
# Changes: shadow test file only. Production is not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

old = '''        self.executor_id = "original-executor"
        self.recovery_actor = "independent-recovery-operator"
'''

new = '''        self.executor_id = "original-executor"
        self.executor_principal_id = "original-executor-principal"
        self.recovery_actor = "independent-recovery-operator"
        self.recovery_principal_id = "independent-recovery-principal"
'''

assert source.count(old) == 1
source = source.replace(old, new)

old = '''                execution_id, proposal_id, executor_id, action_type,
                target_ip, ttl_seconds, status, claimed_at, started_at
            ) VALUES (?, ?, ?, 'temporary_block_ip', '8.8.8.8',
                      300, 'recovery_required',
                      '2026-11-27T10:00:00+00:00',
                      '2026-11-27T10:01:00+00:00')
            """,
            (self.execution_id, self.proposal_id, self.executor_id),
'''

new = '''                execution_id, proposal_id, executor_id,
                executor_principal_id, action_type, target_ip,
                ttl_seconds, status, claimed_at, started_at
            ) VALUES (?, ?, ?, ?, 'temporary_block_ip', '8.8.8.8',
                      300, 'recovery_required',
                      '2026-11-27T10:00:00+00:00',
                      '2026-11-27T10:01:00+00:00')
            """,
            (
                self.execution_id,
                self.proposal_id,
                self.executor_id,
                self.executor_principal_id,
            ),
'''

assert source.count(old) == 1
source = source.replace(old, new)

old = '''            "External state checked by independent operator",
            True,
        )
'''

new = '''            "External state checked by independent operator",
            True,
            self.recovery_principal_id,
        )
'''

assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''                self.executor_id,
                "succeeded",
                "Verified",
                True,
            )
'''

new = '''                self.executor_id,
                "succeeded",
                "Verified",
                True,
                self.executor_principal_id,
            )
'''

assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''                "Verified",
                False,
            )
'''

new = '''                "Verified",
                False,
                self.recovery_principal_id,
            )
'''

assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''                        reason,
                        True,
                    )
'''

new = '''                        reason,
                        True,
                        self.recovery_principal_id,
                    )
'''

assert source.count(old) == 1
source = source.replace(old, new, 1)

marker = '''    def test_external_confirmation_is_mandatory(self):
'''
addition = '''    def test_same_executor_principal_cannot_resolve_recovery(self):
        with self.assertRaises(ExecutionIntegrityError):
            resolve_execution_recovery(
                self.conn,
                self.execution_id,
                self.recovery_actor,
                "succeeded",
                "Attempted self-recovery",
                True,
                self.executor_principal_id,
            )
        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records"
            ).fetchone()[0],
            "recovery_required",
        )

    def test_legacy_execution_without_principal_cannot_be_recovered(self):
        self.conn.execute(
            "UPDATE execution_records SET executor_principal_id = NULL"
        )
        self.conn.commit()

        with self.assertRaises(ExecutionIntegrityError):
            self.resolve()

        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records"
            ).fetchone()[0],
            "recovery_required",
        )

'''

assert source.count(marker) == 1
source = source.replace(marker, addition + marker)

path.write_text(source)
print("RECOVERY_PRINCIPAL_TESTS_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_execution_gateway.py
