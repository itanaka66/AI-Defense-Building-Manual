# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 49 — Chapter 2: Fixing the Relay
# Section: 2.3 Fixing
# Run on: VM 220
# Script 3 of chapter 2 in this part

echo "===== AI DEFENSE RELAY: SAFE NORMALIZATION PATCH ====="

cd /opt/ai-defense-relay

python3 - <<'PY'
import ast
import hashlib
import os
import re
import stat
import tempfile
from pathlib import Path

source_path = Path("/opt/ai-defense-relay/relay.py")
backup_path = Path(
    "/var/backups/ai-defense-relay/20261123-044701/relay.py"
)

original = source_path.read_text(encoding="utf-8")
backup = backup_path.read_bytes()

def sha256(data):
    return hashlib.sha256(data).hexdigest()

if sha256(original.encode("utf-8")) != sha256(backup):
    raise RuntimeError("Backup/source mismatch; refusing modification")

old_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "agent.id",
    "agent.ip",
    "agent.name",
    "manager.name",
    "rule.level",
    "rule.description",
    "rule.id",
    "location",
    "decoder.name",
)'''

new_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)'''

old_function = '''def sanitize_alert(source):
    result = {}
    for field in ALLOWED_FIELDS:
        value = source
        for part in field.split("."):
            if not isinstance(value, dict):
                value = None
                break
            value = value.get(part)

        if value is None:
            continue

        if field == "rule.level":
            if isinstance(value, int) and not isinstance(value, bool):
                result[field] = value
        elif isinstance(value, str):
            result[field] = value[:512]

    return result'''

new_function = '''def sanitize_alert(source):
    if not isinstance(source, dict):
        return None

    result = {}

    for field in ALLOWED_FIELDS:
        value = source
        for part in field.split("."):
            if not isinstance(value, dict):
                value = None
                break
            value = value.get(part)

        if value is None:
            continue

        if field == "timestamp":
            if not isinstance(value, str) or not value or len(value) > 64:
                return None
            result[field] = value

        elif field == "rule.level":
            if (
                isinstance(value, bool)
                or not isinstance(value, int)
                or not 0 <= value <= 16
            ):
                return None
            result[field] = value

        elif field == "rule.groups":
            if not isinstance(value, list) or len(value) > 32:
                return None

            normalized_groups = []
            for group in value:
                if not isinstance(group, str):
                    return None
                group = group.strip().lower()
                if (
                    not group
                    or len(group) > 64
                    or not re.fullmatch(r"[a-z0-9_-]+", group)
                ):
                    return None
                normalized_groups.append(group)

            result[field] = normalized_groups

        elif field in ("rule.id", "agent.id"):
            if not isinstance(value, str):
                return None
            if not re.fullmatch(r"[0-9]{1,16}", value):
                return None
            result[field] = value

        elif field == "rule.description":
            if not isinstance(value, str):
                return None
            result[field] = value[:512]

        elif field == "decoder.name":
            if not isinstance(value, str) or len(value) > 64:
                return None
            result[field] = value

    # VM230 requires timestamp, rule.level, and rule.groups.
    if not all(
        field in result
        for field in ("timestamp", "rule.level", "rule.groups")
    ):
        return None

    return result'''

old_alerts = '''            alerts = [
                sanitize_alert(hit.get("_source", {}))
                for hit in hits
                if isinstance(hit.get("_source"), dict)
            ]'''

new_alerts = '''            alerts = [
                sanitized
                for hit in hits
                if isinstance(hit.get("_source"), dict)
                for sanitized in [sanitize_alert(hit["_source"])]
                if sanitized is not None
            ]'''

for label, old, new in (
    ("allowlist", old_fields, new_fields),
    ("sanitizer", old_function, new_function),
    ("alerts filter", old_alerts, new_alerts),
):
    count = original.count(old)
    if count != 1:
        raise RuntimeError(
            f"Expected exactly one {label} target; found {count}"
        )

proposed = original.replace(old_fields, new_fields)
proposed = proposed.replace(old_function, new_function)
proposed = proposed.replace(old_alerts, new_alerts)

# Syntax validation before writing.
compile(proposed, str(source_path), "exec")
tree = ast.parse(proposed)

# Isolated synthetic tests of the actual proposed sanitizer.
selected = []
for node in tree.body:
    if isinstance(node, (ast.Assign, ast.FunctionDef)):
        if isinstance(node, ast.Assign):
            if any(
                isinstance(target, ast.Name)
                and target.id == "ALLOWED_FIELDS"
                for target in node.targets
            ):
                selected.append(node)
        elif node.name == "sanitize_alert":
            selected.append(node)

namespace = {"re": re}
exec(
    compile(
        ast.Module(body=selected, type_ignores=[]),
        "<isolated-sanitizer-test>",
        "exec",
    ),
    namespace,
)

allowed = namespace["ALLOWED_FIELDS"]
sanitize = namespace["sanitize_alert"]

expected = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)
assert allowed == expected, allowed

sample = {
    "timestamp": "2026-11-23T04:00:00+09:00",
    "agent": {
        "id": "001",
        "ip": "203.0.113.10",
        "name": "must-not-leak",
    },
    "manager": {"name": "must-not-leak"},
    "location": "must-not-leak",
    "rule": {
        "id": "100103",
        "level": 7,
        "groups": [" PostgreSQL ", "ERROR"],
        "description": "PostgreSQL ERROR event detected",
    },
    "decoder": {"name": "json"},
    "full_log": "must-not-leak",
    "data": {"command": "must-not-leak"},
}

result = sanitize(sample)
assert result is not None
assert set(result) == set(expected), set(result)
assert result["rule.groups"] == ["postgresql", "error"]
assert result["agent.id"] == "001"
assert result["decoder.name"] == "json"

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": ["valid", "bad group"]
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": ["x" * 65]
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": ["valid"] * 33
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "level": True
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": "postgresql"
}}) is None

assert sanitize({"rule": sample["rule"]}) is None

print("PREWRITE_SYNTAX=PASS")
print("PREWRITE_ALLOWLIST=PASS")
print("SYNTHETIC_VALID_EVENT=PASS")
print("SYNTHETIC_FORBIDDEN_FIELDS=PASS")
print("SYNTHETIC_INVALID_GROUPS_REJECTED=PASS")
print("SYNTHETIC_INVALID_LEVEL_REJECTED=PASS")
print("SYNTHETIC_REQUIRED_FIELDS=PASS")

# Preserve existing owner and mode; replace atomically.
metadata = source_path.stat()
fd, temporary_name = tempfile.mkstemp(
    prefix=".relay.py.",
    suffix=".tmp",
    dir=str(source_path.parent),
)

try:
    with os.fdopen(fd, "w", encoding="utf-8") as handle:
        handle.write(proposed)
        handle.flush()
        os.fsync(handle.fileno())

    os.chown(temporary_name, metadata.st_uid, metadata.st_gid)
    os.chmod(temporary_name, stat.S_IMODE(metadata.st_mode))
    os.replace(temporary_name, source_path)

    directory_fd = os.open(source_path.parent, os.O_DIRECTORY)
    try:
        os.fsync(directory_fd)
    finally:
        os.close(directory_fd)

except Exception:
    try:
        os.unlink(temporary_name)
    except FileNotFoundError:
        pass
    raise

final = source_path.read_bytes()
compile(final, str(source_path), "exec")

if final != proposed.encode("utf-8"):
    raise RuntimeError("Post-write content mismatch")

if sha256(backup) != sha256(backup_path.read_bytes()):
    raise RuntimeError("Backup integrity changed")

print("SOURCE_WRITE=PASS")
print("POSTWRITE_SYNTAX=PASS")
print("BACKUP_INTEGRITY=PASS")
print("SOURCE_SHA256=" + sha256(final))
print("BACKUP_SHA256=" + sha256(backup))
print("SOURCE_OWNER_MODE=" + oct(stat.S_IMODE(source_path.stat().st_mode)))
print("PATCH_RESULT=SUCCESS")
PY

echo
echo "===== SERVICE AND NETWORK SAFETY ====="
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
