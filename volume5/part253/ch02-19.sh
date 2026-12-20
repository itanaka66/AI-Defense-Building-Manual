# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 19 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_inspect_evidence_store.py")
source = path.read_text()

old = '''        self.key_patch = patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            str(self.key_path),
        )
        self.key_patch.start()
'''
assert source.count(old) == 1
source = source.replace(old, "", 1)

old = '''            nonce=self.NONCE,
            raw_response=self.make_response() if raw is None else raw,
        )
'''
new = '''            nonce=self.NONCE,
            raw_response=self.make_response() if raw is None else raw,
            verifier_config=self.verifier_config,
        )
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''                now=self.NOW + 2,
            )
'''
new = '''                now=self.NOW + 2,
                verifier_config=self.verifier_config,
            )
'''
assert source.count(old) == 3
source = source.replace(old, new)

old = '''            now=self.NOW + 2,
        )
'''
new = '''            now=self.NOW + 2,
            verifier_config=self.verifier_config,
        )
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-remove-global-key-patch")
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
print("EVIDENCE_STORE_GLOBAL_KEY_PATCH_REMOVED")
print("EVIDENCE_STORE_HELPERS_USE_EXPLICIT_CONFIG")
print("AST_PARSE_PASS")
PY
