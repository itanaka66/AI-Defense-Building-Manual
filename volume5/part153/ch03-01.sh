# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 3: Creating the Executor
# Section: 3.1 The Executor Program
# Run on: LXC401
# Script 1 of chapter 3 in this part

cat > /usr/local/libexec/firewall-executor <<'PY'
#!/usr/bin/python3
import ipaddress
import json
import subprocess
import sys

NFT = "/usr/sbin/nft"
MAX_INPUT = 4096

def output(data, code=0):
    print(json.dumps(data, ensure_ascii=True, separators=(",", ":")))
    raise SystemExit(code)

def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("duplicate JSON key")
        result[key] = value
    return result

if __name__ == "__main__":
    if len(sys.argv) != 1:
        output({"ok": False, "error": "arguments_not_allowed"}, 2)

    if sys.stdin.isatty():
        output({"ok": False, "error": "stdin_required"}, 2)

    raw = sys.stdin.buffer.read(MAX_INPUT + 1)
    if len(raw) > MAX_INPUT:
        output({"ok": False, "error": "input_too_large"}, 2)

    try:
        request = json.loads(raw.decode("utf-8"), object_pairs_hook=unique_object)
    except Exception:
        output({"ok": False, "error": "invalid_json"}, 2)

    if not isinstance(request, dict) or not isinstance(request.get("action"), str):
        output({"ok": False, "error": "invalid_request"}, 2)

    action = request["action"]

    if action == "status":
        if set(request) != {"action"}:
            output({"ok": False, "error": "unexpected_fields"}, 2)
        if __import__("os").geteuid() != 0:
            output({"ok": False, "error": "root_required"}, 3)

        try:
            result = subprocess.run(
                [NFT, "-j", "list", "table", "inet", "filter"],
                capture_output=True, text=True, timeout=5, check=False
            )
        except Exception:
            output({"ok": False, "error": "nft_execution_failed"}, 4)

        if result.returncode != 0:
            output({"ok": False, "error": "nft_table_unavailable"}, 4)

        try:
            state = json.loads(result.stdout)
            set_present = any(
                isinstance(item, dict)
                and isinstance(item.get("set"), dict)
                and item["set"].get("name") == "dynamic_block_v4"
                for item in state.get("nftables", [])
            )
        except Exception:
            output({"ok": False, "error": "nft_output_invalid"}, 4)

        output({
            "ok": True,
            "action": "status",
            "table": "inet filter",
            "dynamic_set": "dynamic_block_v4",
            "dynamic_set_present": set_present,
            "mutated": False
        })

    elif action == "dry_run":
        if set(request) != {"action", "ip", "ttl"}:
            output({"ok": False, "error": "unexpected_fields"}, 2)

        address = request["ip"]
        ttl = request["ttl"]

        if not isinstance(address, str):
            output({"ok": False, "error": "invalid_ip"}, 2)
        if type(ttl) is not int or not 1 <= ttl <= 900:
            output({"ok": False, "error": "invalid_ttl"}, 2)

        try:
            ip = ipaddress.ip_address(address)
        except ValueError:
            output({"ok": False, "error": "invalid_ip"}, 2)

        if (
            ip.version != 4
            or not ip.is_global
            or ip.is_multicast
            or ip.is_reserved
            or ip.is_loopback
            or ip.is_link_local
            or ip.is_unspecified
        ):
            output({"ok": False, "error": "ip_not_permitted"}, 2)

        output({
            "ok": True,
            "action": "dry_run",
            "ip": str(ip),
            "ttl": ttl,
            "would_modify_firewall": True,
            "executed": False
        })

    else:
        output({"ok": False, "error": "unsupported_action"}, 2)
PY
