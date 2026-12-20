# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 3: Checking Inside match
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
source = p.read_text()

old = '''    def contains_jump_or_goto(value):
        if isinstance(value, dict):
            if "jump" in value or "goto" in value:
                return True
            return any(contains_jump_or_goto(v) for v in value.values())
        if isinstance(value, list):
            return any(contains_jump_or_goto(v) for v in value)
        return False

    for item in items:
'''

new = '''    def contains_jump_or_goto(value):
        if isinstance(value, dict):
            if "jump" in value or "goto" in value:
                return True
            return any(contains_jump_or_goto(v) for v in value.values())
        if isinstance(value, list):
            return any(contains_jump_or_goto(v) for v in value)
        return False

    def valid_match(match):
        if not isinstance(match, dict) or set(match) != {"op", "left", "right"}:
            return False

        op = match["op"]
        left = match["left"]
        right = match["right"]

        if op not in ("==", "in") or not isinstance(left, dict) or len(left) != 1:
            return False

        if set(left) == {"meta"} and isinstance(left["meta"], dict):
            meta = left["meta"]
            if set(meta) != {"key"}:
                return False
            if meta["key"] == "iifname":
                return op == "==" and right == "lo"
            if meta["key"] == "l4proto":
                return op == "==" and right == "ipv6-icmp"
            return False

        if set(left) == {"ct"} and isinstance(left["ct"], dict):
            ct = left["ct"]
            return (
                set(ct) == {"key"}
                and ct["key"] == "state"
                and op == "in"
                and (
                    right == "invalid"
                    or right == ["established", "related"]
                )
            )

        if set(left) != {"payload"} or not isinstance(left["payload"], dict):
            return False

        payload = left["payload"]
        if set(payload) != {"protocol", "field"}:
            return False

        protocol = payload["protocol"]
        field = payload["field"]

        if protocol == "ip" and field == "protocol":
            return op == "==" and right == "icmp"

        if protocol == "ip" and field == "saddr":
            if op not in ("==", "in"):
                return False
            if isinstance(right, str):
                return right in ("@" + SET, SET)
            if not isinstance(right, dict) or set(right) != {"set"}:
                return False
            values = right["set"]
            if isinstance(values, str):
                return values in ("@" + SET, SET)
            if not isinstance(values, list) or not values:
                return False
            if len(values) == 1 and isinstance(values[0], str):
                return values[0] in ("@" + SET, SET)
            if len(values) != 1 or not isinstance(values[0], dict):
                return False
            prefix = values[0].get("prefix")
            if not isinstance(prefix, dict) or set(prefix) != {"addr", "len"}:
                return False
            if not isinstance(prefix["addr"], str) or type(prefix["len"]) is not int:
                return False
            try:
                network = ipaddress.ip_network(
                    (prefix["addr"], prefix["len"]), strict=True
                )
            except ValueError:
                return False
            return network.version == 4

        if protocol == "tcp" and field == "dport":
            if op != "==" or not isinstance(right, dict) or set(right) != {"set"}:
                return False
            ports = right["set"]
            return (
                isinstance(ports, list)
                and bool(ports)
                and all(type(port) is int and 1 <= port <= 65535 for port in ports)
                and len(set(ports)) == len(ports)
            )

        return False

    for item in items:
'''

if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: insertion point mismatch")

source = source.replace(old, new, 1)

old_check = '''            for expression in candidate["expr"]:
                if (
                    not isinstance(expression, dict)
                    or len(expression) != 1
                    or next(iter(expression)) not in {"match", "accept", "drop"}
                ):
                    raise FirewallError("nft_snapshot_expression_unsupported")
            if contains_jump_or_goto(candidate["expr"]):
'''

new_check = '''            for expression in candidate["expr"]:
                if (
                    not isinstance(expression, dict)
                    or len(expression) != 1
                    or next(iter(expression)) not in {"match", "accept", "drop"}
                ):
                    raise FirewallError("nft_snapshot_expression_unsupported")
                if "match" in expression and not valid_match(expression["match"]):
                    raise FirewallError("nft_snapshot_match_unsupported")
            if contains_jump_or_goto(candidate["expr"]):
'''

if source.count(old_check) != 1:
    raise SystemExit("PATCH_ABORTED: validation point mismatch")

p.write_text(source.replace(old_check, new_check, 1))
print("MATCH_INTERNAL_VALIDATION_PATCHED")
PY
