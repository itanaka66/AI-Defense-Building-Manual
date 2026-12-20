# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 215 — Chapter 4: Handling Anomalies
# Section: 4.4 When the Module Cannot Be Imported
# Run on: LXC401
# Script 4 of chapter 4 in this part

PYTHONPATH=/usr/local/libexec/firewall-executor-test python3 - <<'PY'
import contextlib
import io
import json
import runpy
import sys
import types

path = "/usr/local/libexec/firewall-executor-test/firewall-executor-test"
request = {
    "action": "inspect",
    "operation_id": "a22205ce-a682-4819-af6a-c0b789ac5489",
    "request_digest": "34e054891b4a6bbd2d9b6a8ff01191cfabd47ae16dae25efd7c48bae13a0f6ec"
}
db = types.ModuleType("firewall_authorization_db")
db.AuthorizationRegistrationError = type("AuthorizationRegistrationError", (Exception,), {})
db.lookup_execution_claim = lambda op, dg: {
    "operation_id": op, "request_digest": dg, "ip": "8.8.8.8",
    "status": "authorized", "expires_at": 9999999999, "claim": None
}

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
    sys.modules["firewall_nftables"] = None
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
    "ERROR_JSON": isinstance(result, dict) and result.get("error") == "nft_inspection_module_unavailable",
    "EXIT_CODE_4": exit_code == 4,
    "MUTATED_FALSE": isinstance(result, dict) and result.get("mutated") is False,
}
for name, ok in checks.items():
    print(f"{name}: {'PASS' if ok else 'FAIL'}")
print("CLI_OUTPUT:", out.getvalue().strip())
print(f"RESULT: {sum(checks.values())}/{len(checks)} PASS")
print("REAL_DATABASE_INVOKED: false")
print("REAL_NFTABLES_INVOKED: false")
PY
