# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 1: Adding inspect
# Section: 1.2 Looking at the Set and the Rules Separately
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 -c '
from pathlib import Path
import py_compile
p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()
backup = Path("/usr/local/libexec/firewall-executor.pre-inspect-semantics")
if not backup.exists():
    backup.write_bytes(p.read_bytes())
old_ip = """            matches = [item["elem"] for item in elements if isinstance(item, dict) and isinstance(item.get("elem"), dict) and item["elem"].get("val") == record["ip"]]"""
new_ip = """            import ipaddress
            target_ip = ipaddress.ip_address(record["ip"])
            if not isinstance(target_ip, ipaddress.IPv4Address) or not target_ip.is_global or str(target_ip) != record["ip"]:
                raise ValueError("invalid_authorized_ip")
            matches = [item["elem"] for item in elements if isinstance(item, dict) and isinstance(item.get("elem"), dict) and item["elem"].get("val") == str(target_ip)]"""
old_tail = """        active = element is not None and remaining > 0
        output({"ok": True, "action": "inspect", "authorization": record, "firewall_state": "present" if active else "absent", "blocked": active, "remaining_seconds": remaining, "mutated": False})"""
new_tail = """        set_membership = element is not None and remaining > 0
        input_rules = [item["rule"] for item in state.get("nftables", []) if isinstance(item, dict) and isinstance(item.get("rule"), dict) and item["rule"].get("family") == "inet" and item["rule"].get("table") == "filter" and item["rule"].get("chain") == "input"]
        drop_rule_present = any("dynamic_block_v4" in json.dumps(rule, sort_keys=True) and '"'"'"drop"'"'"' in json.dumps(rule, sort_keys=True) for rule in input_rules)
        output({"ok": True, "action": "inspect", "authorization": record, "firewall_state": "set_present", "set_membership": set_membership, "drop_rule_present": drop_rule_present, "effective_blocked": set_membership and drop_rule_present, "remaining_seconds": remaining, "mutated": False})"""
if s.count(old_ip) != 1 or s.count(old_tail) != 1:
    raise SystemExit("expected_source_not_unique; no_change")
updated = s.replace(old_ip, new_ip).replace(old_tail, new_tail)
compile(updated, str(p), "exec")
p.write_text(updated)
py_compile.compile(str(p), doraise=True)
print("backup_created=PASS")
print("ip_validation=ADDED")
print("separate_set_and_drop_rule_checks=ADDED")
print("python_syntax=PASS")
'
