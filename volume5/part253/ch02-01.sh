# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

changes = {}

p = Path("tests/test_firewall_execution_claim_gate.py")
s = p.read_text()
old = '''        self.evidence_key_patch = patch.object(
            inspect_verifier.settings,
            "firewall_evidence_public_key_file",
            str(self.evidence_public_path),
        )
        self.evidence_key_patch.start()
'''
new = '''        self.verifier_config = inspect_verifier.InspectEvidenceVerifierConfig(
            key_id=inspect_verifier.EXPECTED_KEY_ID,
            public_key_path=str(self.evidence_public_path),
        )
'''
assert s.count(old) == 1
s = s.replace(old, new)
old = '''    def tearDown(self):
        self.evidence_key_patch.stop()
        self.tempdir.cleanup()
'''
new = '''    def tearDown(self):
        self.tempdir.cleanup()
'''
assert s.count(old) == 1
s = s.replace(old, new)
old = '''    def _start(self):
        with patch.object(analysis_history, "DB_PATH", self.db_path):
            return start_execution_from_database(
                self.execution_id, "claim-gate-test"
            )
'''
new = '''    def _start(self):
        return start_execution_from_database(
            self.execution_id,
            "claim-gate-test",
            db_path=self.db_path,
            verifier_config=self.verifier_config,
        )
'''
assert s.count(old) == 1
s = s.replace(old, new)
old = '''                raw_response=raw,
            )
'''
new = '''                raw_response=raw,
                verifier_config=self.verifier_config,
            )
'''
assert s.count(old) == 1
s = s.replace(old, new)
ast.parse(s)
changes[p] = s

p = Path("tests/test_firewall_claim_gate_e2e.py")
s = p.read_text()
old = '''            key_patch = patch.object(
                inspect_verifier.settings,
                "firewall_evidence_public_key_file",
                str(public_key_path),
            )
            key_patch.start()
            self.addCleanup(key_patch.stop)
'''
new = '''            verifier_config = inspect_verifier.InspectEvidenceVerifierConfig(
                key_id=inspect_verifier.EXPECTED_KEY_ID,
                public_key_path=str(public_key_path),
            )
'''
assert s.count(old) == 1
s = s.replace(old, new)
old = '''                        raw_response=raw_evidence,
                    )
'''
new = '''                        raw_response=raw_evidence,
                        verifier_config=verifier_config,
                    )
'''
assert s.count(old) == 1
s = s.replace(old, new)
old = '''                started = start_execution_from_database(
                    execution_id, "claim-gate-e2e-executor"
                )
'''
new = '''                started = start_execution_from_database(
                    execution_id,
                    "claim-gate-e2e-executor",
                    db_path=db_path,
                    verifier_config=verifier_config,
                )
'''
assert s.count(old) == 1
s = s.replace(old, new)
ast.parse(s)
changes[p] = s

backups = []
for path, content in changes.items():
    backup = path.with_name(path.name + ".bak-explicit-test-config")
    if backup.exists():
        raise SystemExit(f"ABORT backup exists: {backup}")
    backups.append((path, backup, content))

for path, backup, content in backups:
    shutil.copy2(path, backup)
    fd, tmp = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w") as f:
            f.write(content)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, path)
    except Exception:
        try:
            os.unlink(tmp)
        except FileNotFoundError:
            pass
        raise
    print(f"BACKUP_CREATED {backup}")

print("GATE_TESTS_EXPLICIT_DB_AND_VERIFIER_CONFIG_ADDED")
for path in changes:
    ast.parse(path.read_text())
print("AST_PARSE_PASS")
PY
