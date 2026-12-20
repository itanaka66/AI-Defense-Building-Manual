# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 169 — Chapter 3: Adding lookup to the Executor
# Section: 3.2 Trying It
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 - <<'PY'
import json
import subprocess

exe = "/usr/local/libexec/firewall-executor"
op = "22222222-2222-4222-8222-222222222222"
digest = "a" * 64

def run(request):
    return subprocess.run(
        [exe],
        input=json.dumps(request, separators=(",", ":")),
        text=True,
        capture_output=True,
        timeout=5,
    )

r = run({
    "action": "lookup",
    "operation_id": op,
    "request_digest": digest,
})
assert r.returncode == 0, (r.returncode, r.stdout, r.stderr)
data = json.loads(r.stdout)
assert data == {
    "ok": False,
    "action": "lookup",
    "error": "not_found",
    "mutated": False,
}, data
print("PASS: unknown lookup returns uniform not_found")

r = run({
    "action": "lookup",
    "operation_id": op,
    "request_digest": digest,
    "extra": True,
})
assert r.returncode == 2, (r.returncode, r.stdout)
assert json.loads(r.stdout)["error"] == "unexpected_fields"
print("PASS: unexpected fields rejected")

r = run({"action": "status"})
assert r.returncode == 0, (r.returncode, r.stdout, r.stderr)
assert json.loads(r.stdout)["action"] == "status"
print("PASS: existing status action unchanged")

r = run({
    "action": "lookup",
    "operation_id": "invalid",
    "request_digest": digest,
})
assert r.returncode == 2, (r.returncode, r.stdout)
assert json.loads(r.stdout)["error"] == "lookup_rejected"
print("PASS: invalid UUID rejected")

print("ALL EXECUTOR LOOKUP TESTS PASSED")
PY
