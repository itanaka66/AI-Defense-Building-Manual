# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 241 — Chapter 3: The Old Snapshot Tests
# Run on: LXC401
# Script 2 of chapter 3 in this part

cd /usr/local/libexec/firewall-executor-test && python3 - <<'PY'
import ast
import os
import stat
import tempfile
from pathlib import Path

path = Path("firewall_nftables.py")
source = path.read_text()
original = source
backup = path.with_name(path.name + ".pre-five-snapshot-guards")

if backup.exists():
    raise SystemExit("ABORT_BACKUP_ALREADY_EXISTS")

replacements = [
    (
        '''        if type(expires) is not int or expires < 0:
            raise FirewallError("nft_snapshot_expiry_invalid")
        if value == address:
''',
        '''        if type(expires) is not int or expires < 0:
            raise FirewallError("nft_snapshot_expiry_invalid")
        if expires > entry["timeout"]:
            raise FirewallError("nft_snapshot_expiry_invalid")
        if value == address:
''',
    ),
    (
        '''            rule_chain = candidate.get("chain")
            rule_handle = candidate.get("handle")
            if (
''',
        '''            rule_chain = candidate.get("chain")
            rule_handle = candidate.get("handle")
            comment = candidate.get("comment")
            if "comment" in candidate and not isinstance(comment, str):
                raise FirewallError("nft_snapshot_rule_invalid")
            if comment == "ai-defense-dynamic-block" and rule_chain != CHAIN:
                raise FirewallError("nft_snapshot_dynamic_rule_ambiguous")
            if (
''',
    ),
    (
        '''            if not isinstance(candidate.get("expr"), list):
                raise FirewallError("nft_snapshot_rule_invalid")
            for expression in candidate["expr"]:
''',
        '''            if not isinstance(candidate.get("expr"), list):
                raise FirewallError("nft_snapshot_rule_invalid")
            verdict_count = sum(
                1 for expression in candidate["expr"]
                if isinstance(expression, dict)
                and any(key in expression for key in ("accept", "drop"))
            )
            if verdict_count > 1:
                raise FirewallError("nft_snapshot_rule_invalid")
            for expression in candidate["expr"]:
''',
    ),
    (
        '''                    if any(name not in table_set_names for name in referenced_sets):
                        raise FirewallError("nft_snapshot_set_reference_invalid")
            if contains_jump_or_goto(candidate["expr"]):
''',
        '''                    if any(name not in table_set_names for name in referenced_sets):
                        raise FirewallError("nft_snapshot_set_reference_invalid")
                    if referenced_sets and comment != "ai-defense-dynamic-block":
                        raise FirewallError("nft_snapshot_set_reference_ambiguous")
            if contains_jump_or_goto(candidate["expr"]):
''',
    ),
]

for old, new in replacements:
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"ABORT_REPLACEMENT_COUNT expected=1 actual={count}")
    source = source.replace(old, new, 1)

if source == original:
    raise SystemExit("ABORT_NO_CHANGE")

ast.parse(source, filename=str(path))
mode = stat.S_IMODE(path.stat().st_mode)
backup.write_text(original)
os.chmod(backup, mode)

fd, temporary = tempfile.mkstemp(
    prefix=path.name + ".", suffix=".tmp", dir=str(path.parent)
)
try:
    with os.fdopen(fd, "w") as stream:
        stream.write(source)
        stream.flush()
        os.fsync(stream.fileno())
    os.chmod(temporary, mode)
    ast.parse(Path(temporary).read_text(), filename=str(path))
    os.replace(temporary, path)
except Exception:
    if os.path.exists(temporary):
        os.unlink(temporary)
    raise

print("PATCH_APPLIED")
print("AST_PARSE_PASS")
print(f"BACKUP={backup}")
print(f"UPDATED_BYTES={path.stat().st_size}")
PY
