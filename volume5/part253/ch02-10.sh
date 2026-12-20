# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 10 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_claim_transport.py")
source = path.read_text()

old = '''            claim_id=CLAIM_ID,
            nonce="b" * 64,
        )

    @patch("app.services.firewall_claim_transport.verify_inspect_json")
'''
new = '''            claim_id=CLAIM_ID,
            nonce="b" * 64,
            verifier_config=None,
        )

    @patch("app.services.firewall_claim_transport.verify_inspect_json")
'''
assert source.count(old) == 1
updated = source.replace(old, new, 1)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-inspect-verifier-none-assertion")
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
print("LEGACY_VERIFIER_EXPECTATION_UPDATED")
print("AST_PARSE_PASS")
PY
