# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 2: Checking with a Copy of the Production Executor
# Section: 2.3 When Signing Fails
# Run on: LXC401
# Script 8 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/firewall-executor-inspect-signing")
s = p.read_text()

old = '''    key = load_private_key("/etc/firewall-executor/inspect-ed25519.pem")
    evidence = create_envelope(
        payload, key, "lxc401-inspect-ed25519-v1"
    )
    output({
        "ok": True,
        "action": "inspect",
        "evidence": evidence,
        "mutated": False,
    })
'''
new = '''    try:
        key = load_private_key("/etc/firewall-executor/inspect-ed25519.pem")
        evidence = create_envelope(
            payload, key, "lxc401-inspect-ed25519-v1"
        )
    except Exception:
        output({
            "ok": False,
            "action": "inspect",
            "error": "inspect_signing_failed",
            "mutated": False,
        }, 4)
    output({
        "ok": True,
        "action": "inspect",
        "evidence": evidence,
        "mutated": False,
    })
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: signing block mismatch")
p.write_text(s.replace(old, new))
print("UPDATED: signing failures now fail closed")
PY
