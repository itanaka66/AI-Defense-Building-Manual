# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 23 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_inspect_evidence.py")
source = path.read_text()

old = '''        self.path_patch = patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            str(self.key_path),
        )
        self.path_patch.start()
'''
new = '''        self.verifier_config = verifier.InspectEvidenceVerifierConfig(
            key_id=verifier.EXPECTED_KEY_ID,
            public_key_path=str(self.key_path),
        )
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''    def tearDown(self):
        self.path_patch.stop()
        self.temp_dir.cleanup()
'''
new = '''    def tearDown(self):
        self.temp_dir.cleanup()
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''            "now": self.now,
        }
'''
new = '''            "now": self.now,
            "verifier_config": self.verifier_config,
        }
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-explicit-verifier-fixture")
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
print("VERIFIER_TEST_FIXTURE_USES_EXPLICIT_CONFIG")
print("GLOBAL_KEY_PATH_FIXTURE_REMOVED")
print("AST_PARSE_PASS")
PY
