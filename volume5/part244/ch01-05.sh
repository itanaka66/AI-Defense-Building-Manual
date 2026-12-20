# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 244 — Chapter 1: A Dedicated Test Key for Authorization
# Run on: LXC401
# Script 5 of chapter 1 in this part

cd /usr/local/libexec/firewall-executor-test && python3 - <<'PY'
import ast
import importlib.util
from pathlib import Path
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey

test_file = Path("firewall_authorization.py")
prod_file = Path("/usr/local/libexec/firewall_authorization.py")

test_source = test_file.read_text()
prod_source = prod_file.read_text()
ast.parse(test_source)
ast.parse(prod_source)

spec = importlib.util.spec_from_file_location("test_firewall_authorization", test_file)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

raw = Path(module.PUBLIC_KEY_PATH).read_bytes()
if len(raw) != 32:
    raise SystemExit("FAIL: test public key is not 32 bytes")
Ed25519PublicKey.from_public_bytes(raw)

expected_test = 'PUBLIC_KEY_PATH = "/etc/firewall-executor-test/authorization-ed25519.pub"'
expected_prod = 'PUBLIC_KEY_PATH = "/etc/firewall-executor/authorization-ed25519.pub"'
if expected_test not in test_source:
    raise SystemExit("FAIL: test key path mismatch")
if expected_prod not in prod_source:
    raise SystemExit("FAIL: production key path changed")

print("TEST_MODULE_AST_PASS")
print("PRODUCTION_MODULE_AST_PASS")
print("TEST_PUBLIC_KEY_LOAD_PASS")
print("TEST_PUBLIC_KEY_BYTES=", len(raw))
print("TEST_KEY_PATH_ISOLATED")
print("PRODUCTION_KEY_PATH_UNCHANGED")
PY
