# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_inspect_evidence.py")
source = path.read_text()

old = '''    def test_accepts_valid_signed_inspect_response(self):
        payload = self.verify()
        self.assertEqual(payload["operation_id"], self.operation_id)
        self.assertIs(payload["mutated"], False)

'''
new = '''    def test_accepts_valid_signed_inspect_response(self):
        payload = self.verify()
        self.assertEqual(payload["operation_id"], self.operation_id)
        self.assertIs(payload["mutated"], False)

    def test_explicit_verifier_config_ignores_global_key_path(self):
        config = verifier.InspectEvidenceVerifierConfig(
            key_id=verifier.EXPECTED_KEY_ID,
            public_key_path=str(self.key_path),
        )
        with patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            "/nonexistent/production-verifier-key.pub",
        ):
            payload = self.verify(verifier_config=config)
        self.assertEqual(payload["operation_id"], self.operation_id)

'''
assert source.count(old) == 1
updated = source.replace(old, new, 1)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-explicit-verifier-config-test")
if backup.exists():
    raise SystemExit(f"ABORT backup exists: {backup}")
shutil.copy2(path, backup)

fd, tmp = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(updated)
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
print("EXPLICIT_VERIFIER_INDEPENDENCE_TEST_ADDED")
print("AST_PARSE_PASS")
PY
