# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 15 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_inspect_cross_system.py")
source = path.read_text()

old = '''        self.settings_patch = patch.object(
            verifier.settings,
            'firewall_evidence_public_key_file',
            str(self.public_key_path),
        )
        self.settings_patch.start()
        self.addCleanup(self.settings_patch.stop)
'''
new = '''        self.verifier_config = verifier.InspectEvidenceVerifierConfig(
            key_id=verifier.EXPECTED_KEY_ID,
            public_key_path=str(self.public_key_path),
        )
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''            nonce=self.nonce if nonce is None else nonce,
            now=self.now,
        )
'''
new = '''            nonce=self.nonce if nonce is None else nonce,
            now=self.now,
            verifier_config=self.verifier_config,
        )
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-explicit-verifier-config")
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
print("CROSS_SYSTEM_EXPLICIT_VERIFIER_CONFIG_ADDED")
print("AST_PARSE_PASS")
PY
