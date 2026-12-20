# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 215 — Chapter 2: Replacing inspect
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 - <<'PY'
import ast
import hashlib
from pathlib import Path

path = Path("/usr/local/libexec/firewall-executor-test/firewall-executor-test")
source = path.read_text()
expected = "5debdf85c019b15a09321136c0ea44195c7cc2ca06084552caee419eb0f885ec"
actual = hashlib.sha256(source.encode()).hexdigest()
if actual != expected:
    raise SystemExit("ABORT: source hash mismatch: " + actual)

start_marker = '        try:\n            result = subprocess.run([NFT, "-j", "list", "table", "inet", "filter"]'
end_marker = '    else:\n        output({"ok": False, "error": "unsupported_action"}, 2)'
if source.count(start_marker) != 1 or source.count(end_marker) != 1:
    raise SystemExit("ABORT: replacement anchors are not unique")

replacement_lines = [
'        try:',
'            from firewall_nftables import inspect_installation_state, inspect_block_details, FirewallError',
'        except Exception:',
'            output({"ok": False, "action": "inspect", "error": "nft_inspection_module_unavailable", "mutated": False}, 4)',
'        try:',
'            installation = inspect_installation_state()',
'            if not isinstance(installation, dict) or set(installation) != {"installed", "set_present", "rule_present", "rule_handle"}:',
'                raise RuntimeError("invalid_installation_result")',
'            if type(installation["installed"]) is not bool or type(installation["set_present"]) is not bool or type(installation["rule_present"]) is not bool:',
'                raise RuntimeError("invalid_installation_result")',
'            if installation["installed"] != (installation["set_present"] and installation["rule_present"]):',
'                raise RuntimeError("inconsistent_installation_result")',
'            if not installation["installed"]:',
'                output({"ok": True, "action": "inspect", "authorization": record, **inspection_state, "firewall_state": "set_absent", "set_membership": False, "candidate_drop_rule": False, "effective_blocked": None, "mutated": False})',
'            details = inspect_block_details(record["ip"])',
'            if not isinstance(details, dict) or set(details) != {"present", "expires_seconds"} or type(details["present"]) is not bool:',
'                raise RuntimeError("invalid_block_inspection_result")',
'            remaining = details["expires_seconds"]',
'            if details["present"] and (type(remaining) is not int or remaining < 0):',
'                raise RuntimeError("invalid_block_expiry")',
'            if not details["present"] and remaining is not None:',
'                raise RuntimeError("inconsistent_block_inspection_result")',
'        except FirewallError as exc:',
'            code = str(exc) or "nft_inspection_failed"',
'            output({"ok": False, "action": "inspect", "error": code, "mutated": False}, 4)',
'        except Exception:',
'            output({"ok": False, "action": "inspect", "error": "nft_inspection_failed", "mutated": False}, 4)',
'        output({"ok": True, "action": "inspect", "authorization": record, **inspection_state, "firewall_state": "installed", "set_membership": details["present"], "candidate_drop_rule": True, "effective_blocked": None, "remaining_seconds": remaining, "mutated": False})',
]
replacement = "\n".join(replacement_lines) + "\n"
start = source.index(start_marker)
end = source.index(end_marker, start)
candidate = source[:start] + replacement + source[end:]
ast.parse(candidate)
path.write_text(candidate)
print("SOURCE_UPDATED: true")
print("AST_PARSE: PASS")
print("OLD_SHA256:", actual)
print("NEW_SHA256:", hashlib.sha256(candidate.encode()).hexdigest())
PY
