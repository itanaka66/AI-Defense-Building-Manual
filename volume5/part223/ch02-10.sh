# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 2: Checking with a Copy of the Production Executor
# Section: 2.3 When Signing Fails
# Run on: LXC401
# Script 10 of chapter 2 in this part

PYTHONPATH=/usr/local/libexec python3 - <<'PY'
import importlib.util
from importlib.machinery import SourceFileLoader
import firewall_inspect_signing

path = "/usr/local/libexec/firewall-executor-test/firewall-executor-inspect-signing"
loader = SourceFileLoader("executor_test_failure", path)
spec = importlib.util.spec_from_loader("executor_test_failure", loader)
module = importlib.util.module_from_spec(spec)
loader.exec_module(module)

module.inspect_operation_id = "synthetic-operation"
module.inspect_request_digest = "a" * 64
module.inspect_claim_id = "synthetic-claim"
module.inspect_nonce = "b" * 64

original = firewall_inspect_signing.load_private_key
firewall_inspect_signing.load_private_key = lambda _path: (_ for _ in ()).throw(RuntimeError("synthetic failure"))
captured = []

def fake_output(value, code=0):
    captured.append((value, code))
    raise SystemExit(code)

module.output = fake_output
try:
    module.signed_inspect_output({"authorization": {}, "effective_blocked": None})
except SystemExit as exc:
    assert exc.code == 4
finally:
    firewall_inspect_signing.load_private_key = original

response, code = captured[0]
assert response == {
    "ok": False,
    "action": "inspect",
    "error": "inspect_signing_failed",
    "mutated": False,
}
assert code == 4
print("signing_failure: FAIL_CLOSED")
print("unsigned_error_response: OK")
print("exit_code: 4")
PY
