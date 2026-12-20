# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 17 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_inspect_worker.py")
source = path.read_text()

old = '''        key_patch = patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            str(self.key_path),
        )
        key_patch.start()
        self.addCleanup(key_patch.stop)
        self._initialize_database()
'''
new = '''        self.verifier_config = verifier.InspectEvidenceVerifierConfig(
            key_id=verifier.EXPECTED_KEY_ID,
            public_key_path=str(self.key_path),
        )
        self._initialize_database()
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''    ):
        with (
            patch.object(transport, "_db_connection", self._connection),
'''
new = '''    ):
        if verifier_config is None:
            verifier_config = self.verifier_config
        with (
            patch.object(transport, "_db_connection", self._connection),
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''                claim_id=CLAIM_ID,
                now=self.now,
            )
        self.assertEqual(verified["nonce"], NONCE)
'''
new = '''                claim_id=CLAIM_ID,
                now=self.now,
                verifier_config=self.verifier_config,
            )
        self.assertEqual(verified["nonce"], NONCE)
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-remove-worker-global-key-patch")
if backup.exists():
    raise SystemExit(f"ABORT backup exists: {backup}")
shutil.copy2(path, backup)

fd, tmp = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(source)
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
print("WORKER_GLOBAL_KEY_PATCH_REMOVED")
print("WORKER_DEFAULT_VERIFIER_CONFIG_ADDED")
print("AST_PARSE_PASS")
PY
