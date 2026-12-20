# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 103 — Chapter 1: Checking Input After Sanitization
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_verification_service.py
# Purpose: add boundary conditions for the reason and evidence reference after sanitization
# Changes: 1 shadow test file only. No production changes

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a tests/test_execution_verification_service.py \
  tests/test_execution_verification_service.py.pre-sanitizer

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_verification_service.py")
source = path.read_text()

marker = '\n    def test_verification_records_are_immutable(self):\n'
addition = '''
    def test_reason_redacted_to_placeholder_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(reason="password=hunter2")

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0],
            0,
        )

    def test_ip_only_evidence_reference_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(evidence_ref="192.0.2.10")

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0],
            0,
        )

    def test_ip_redacted_url_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(
                evidence_ref="https://192.0.2.10/evidence/123"
            )

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0],
            0,
        )

    def test_redacted_evidence_ref_can_use_sha256_instead(self):
        result = self.record(
            evidence_ref=None,
            evidence_sha256="a" * 64,
        )

        row = self.conn.execute(
            "SELECT evidence_ref, evidence_sha256 "
            "FROM execution_verifications WHERE verification_id = ?",
            (result["verification_id"],),
        ).fetchone()

        self.assertIsNone(row["evidence_ref"])
        self.assertEqual(row["evidence_sha256"], "a" * 64)
'''

if marker not in source:
    raise SystemExit("TEST_INSERT_MARKER_NOT_FOUND")

if "test_reason_redacted_to_placeholder_is_rejected" in source:
    raise SystemExit("TESTS_ALREADY_ADDED")

path.write_text(source.replace(marker, addition + marker))
print("SHADOW_TESTS_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_service -v
