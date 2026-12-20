# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 3: Masking the Wazuh Event Retrieval API Too
# Section: 3.3 Fixing
# Run on: VM 230
# Script 3 of chapter 3 in this part

echo "===== VM230: WAZUH EVENT RESPONSE SANITIZATION FIX ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
import hashlib
import os
import shutil
from pathlib import Path
from datetime import datetime, timezone

path = Path("app/services/wazuh_relay.py")
source = path.read_text(encoding="utf-8")

backup_dir = Path(
    "/var/backups/ai-defense-manager/wazuh-response-sanitization-20261123"
)
backup_dir.mkdir(parents=True, exist_ok=True)
backup = backup_dir / "wazuh_relay.py"

if backup.exists():
    raise RuntimeError(f"Backup already exists: {backup}")

shutil.copy2(path, backup)

def sha256(p):
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

backup_hash = sha256(backup)
original_hash = sha256(path)

if backup_hash != original_hash:
    raise RuntimeError("Backup integrity check failed")

print("BACKUP_CREATED=PASS")
print("BACKUP_SHA256_MATCH=PASS")

updated = source

import_anchor = "from app.schemas.security_event import SecurityEvent\n"
if updated.count(import_anchor) != 1:
    raise RuntimeError("Could not uniquely locate SecurityEvent import")

updated = updated.replace(
    import_anchor,
    import_anchor
    + "from app.services.event_sanitizer import sanitize_event_summary\n",
    1,
)

old_summary = '    summary = (description or "Wazuh security alert")[:512]\n'
new_summary = (
    '    summary = sanitize_event_summary(\n'
    '        description or "Wazuh security alert"\n'
    '    )\n'
)
if updated.count(old_summary) != 1:
    raise RuntimeError("Could not uniquely locate event summary assignment")

updated = updated.replace(old_summary, new_summary, 1)

old_description = (
    '        rule_description=description[:512] if description else None,\n'
)
new_description = (
    '        rule_description=(\n'
    '            sanitize_event_summary(description) if description else None\n'
    '        ),\n'
)
if updated.count(old_description) != 1:
    raise RuntimeError("Could not uniquely locate rule_description assignment")

updated = updated.replace(old_description, new_description, 1)

# Validate syntax before writing.
ast.parse(updated)

path.write_text(updated, encoding="utf-8")

# Preserve the original file's ownership and mode.
shutil.copystat(backup, path)
try:
    st = backup.stat()
    os.chown(path, st.st_uid, st.st_gid)
except PermissionError:
    raise RuntimeError("Unable to preserve source ownership")

print("SOURCE_PATCH=APPLIED")
print("PYTHON_SYNTAX=PASS")
print("SOURCE_SHA256_BEFORE=" + original_hash)
print("SOURCE_SHA256_AFTER=" + sha256(path))
PY

echo
echo "--- Synthetic sanitizer behavior test ---"

venv/bin/python - <<'PY'
from datetime import datetime, timezone

from app.services.wazuh_relay import _convert_alert

description = (
    "Failed login password=synthetic-secret "
    "contact=user@example.com source=203.0.113.10"
)

event = _convert_alert({
    "timestamp": datetime.now(timezone.utc).isoformat(),
    "rule.level": 10,
    "rule.id": "5710",
    "rule.description": description,
    "rule.groups": ["authentication_failed"],
    "agent.id": "001",
})

checks = {
    "EVENT_SUMMARY_SECRET_REDACTED":
        "synthetic-secret" not in event.event_summary,
    "RULE_DESCRIPTION_SECRET_REDACTED":
        "synthetic-secret" not in (event.rule_description or ""),
    "EVENT_SUMMARY_EMAIL_REDACTED":
        "user@example.com" not in event.event_summary,
    "RULE_DESCRIPTION_EMAIL_REDACTED":
        "user@example.com" not in (event.rule_description or ""),
    "EVENT_SUMMARY_IP_REDACTED":
        "203.0.113.10" not in event.event_summary,
    "RULE_DESCRIPTION_IP_REDACTED":
        "203.0.113.10" not in (event.rule_description or ""),
    "EVENT_SUMMARY_LIMIT_512":
        len(event.event_summary) <= 512,
    "RULE_DESCRIPTION_LIMIT_512":
        len(event.rule_description or "") <= 512,
    "EVENT_CATEGORY_PRESERVED":
        event.event_category == "authentication",
}

for name, ok in checks.items():
    print(f"{name}={'PASS' if ok else 'FAIL'}")

print()
print(f"TESTS_PASSED={sum(checks.values())}")
print(f"TESTS_FAILED={len(checks) - sum(checks.values())}")
PY

echo
echo "--- Final source metadata ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' app/services/wazuh_relay.py
sha256sum app/services/wazuh_relay.py

echo
echo "REAL_WAZUH_ACCESSED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
