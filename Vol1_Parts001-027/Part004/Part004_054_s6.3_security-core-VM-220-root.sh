python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

value = "alpha\nbeta\r\ngamma\tdelta\x00epsilon\x7fomega"

result = module.safe_text(value)

print("INPUT REPR :", repr(value))
print("OUTPUT REPR:", repr(result))

assert result is not None
assert "\n" not in result
assert "\r" not in result
assert "\t" not in result
assert "\x00" not in result
assert "\x7f" not in result

print("CONTROL CHARACTER FILTER: PASS")
PY
