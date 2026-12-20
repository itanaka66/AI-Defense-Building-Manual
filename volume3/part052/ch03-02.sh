# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 3: Adding import re
# Section: 3.2 Fixing
# Run on: VM 220
# Script 2 of chapter 3 in this part

echo "===== VM220: APPLY MINIMAL RELAY IMPORT FIX ====="

cd /opt/ai-defense-relay

BACKUP_DIR="/var/backups/ai-defense-relay/20261123-import-re-fix"
install -d -m 700 "$BACKUP_DIR"

echo
echo "--- Create backup ---"
cp -a relay.py "$BACKUP_DIR/relay.py"
sha256sum relay.py "$BACKUP_DIR/relay.py"

echo
echo "--- Add only import re ---"
python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-relay/relay.py")
text = p.read_text(encoding="utf-8")

if "\nimport re\n" in text:
    raise SystemExit("ABORT: import re already exists")

anchor = "import hmac\n"
if text.count(anchor) != 1:
    raise SystemExit("ABORT: import anchor is not unique")

updated = text.replace(anchor, anchor + "import re\n", 1)
p.write_text(updated, encoding="utf-8")
print("IMPORT_RE_ADDED=YES")
PY

echo
echo "--- Python syntax check ---"
python3 -m py_compile relay.py
echo "PYTHON_COMPILE=PASS"

echo
echo "--- Sanitizer unit test (synthetic data only) ---"
python3 - <<'PY'
import importlib.util
import sys

spec = importlib.util.spec_from_file_location(
    "relay_test_module", "/opt/ai-defense-relay/relay.py"
)
module = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = module
spec.loader.exec_module(module)

sample = {
    "timestamp": "2026-11-23T00:00:00Z",
    "rule": {
        "id": "5710",
        "level": 5,
        "groups": ["syslog", "authentication"],
        "description": "synthetic test event",
    },
    "decoder": {"name": "test-decoder"},
    "agent": {"id": "001"},
    "full_log": "MUST_NOT_BE_INCLUDED",
    "data": {"secret": "MUST_NOT_BE_INCLUDED"},
}

result = module.sanitize_alert(sample)

assert result is not None
assert set(result).issubset(set(module.ALLOWED_FIELDS))
assert "full_log" not in result
assert "data" not in result
assert result["rule.groups"] == ["syslog", "authentication"]

print("SANITIZER_TEST=PASS")
print("ALLOWLIST_ONLY=PASS")
print("SENSITIVE_FIELDS_EXCLUDED=PASS")
print("TEST_EVENT_VALUES_DISPLAYED=NO")
PY

echo
echo "--- Final source integrity ---"
sha256sum relay.py "$BACKUP_DIR/relay.py"
stat -c 'owner=%U:%G mode=%a size=%s' relay.py
grep -n '^import re$' relay.py

echo
echo "BACKUP=$BACKUP_DIR/relay.py"
echo "SERVICE_RESTARTED=NO"
echo "INDEXER_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
echo "OLLAMA_REQUESTED=NO"
