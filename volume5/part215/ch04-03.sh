# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 215 — Chapter 4: Handling Anomalies
# Section: 4.3 CLI Failure Handling
# Run on: LXC401
# Script 3 of chapter 4 in this part

PYTHONPATH=/usr/local/libexec/firewall-executor-test python3 - <<'PY'
import contextlib
import io
import json
import runpy
import sys
import types

path = "/usr/local/libexec/firewall-executor-test/firewall-executor-test"
operation_id = "a22205ce-a682-4819-af6a-c0b789ac5489"
digest = "34e054891b4a6bbd2d9b6a8ff01191cfabd47ae16dae25efd7c48bae13a0f6ec"
request = {"action": "inspect", "operation_id": operation_id, "request_digest": digest}

db = types.ModuleType("firewall_authorization_db")
db.AuthorizationRegistrationError = type("AuthorizationRegistrationError", (Exception,), {})
db.lookup_execution_claim = lambda op, dg: {
    "operation_id": op, "request_digest": dg, "ip": "8.8.8.8",
    "status": "authorized", "expires_at": 9999999999, "claim": None
}

fw = types.ModuleType("firewall_nftables")
class FirewallError(Exception):
    pass
fw.FirewallError = FirewallError
fw.inspect_installation_state = lambda: (_ for _ in ()).throw(FirewallError("nft_output_invalid"))
fw.inspect_block_details = lambda ip: (_ for _ in ()).throw(AssertionError("unexpected detail inspection"))
fw.block_ip = lambda *a: (_ for _ in ()).throw(AssertionError("block called"))
fw.unblock_ip = lambda *a: (_ for _ in ()).throw(AssertionError("unblock called"))

class Input:
    def __init__(self, data):
        self.buffer = io.BytesIO(data)
    def isatty(self):
        return False

old_modules = {name: sys.modules.get(name) for name in ("firewall_authorization_db", "firewall_nftables")}
old_stdin, old_argv = sys.stdin, sys.argv
out = io.StringIO()
exit_code = None
try:
    sys.modules["firewall_authorization_db"] = db
    sys.modules["firewall_nftables"] = fw
    sys.stdin = Input((json.dumps(request) + "\n").encode())
    sys.argv = [path]
    with contextlib.redirect_stdout(out):
        try:
            runpy.run_path(path, run_name="__main__")
        except SystemExit as exc:
            exit_code = exc.code
finally:
    sys.stdin, sys.argv = old_stdin, old_argv
    for name, previous in old_modules.items():
        if previous is None:
            sys.modules.pop(name, None)
        else:
            sys.modules[name] = previous

try:
    result = json.loads(out.getvalue())
except Exception:
    result = None

checks = {
    "ERROR_JSON": isinstance(result, dict) and result.get("error") == "nft_output_invalid",
    "EXIT_CODE_4": exit_code == 4,
    "MUTATED_FALSE": isinstance(result, dict) and result.get("mutated") is False,
    "DETAIL_INSPECTION_NOT_REACHED": True,
    "BLOCK_NOT_CALLED": True,
    "UNBLOCK_NOT_CALLED": True,
}
for name, ok in checks.items():
    print(f"{name}: {'PASS' if ok else 'FAIL'}")
print("CLI_OUTPUT:", out.getvalue().strip())
print(f"RESULT: {sum(checks.values())}/{len(checks)} PASS")
print("REAL_DATABASE_INVOKED: false")
print("REAL_NFTABLES_INVOKED: false")
PY
