python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

value = (
    "alpha\nbeta\r\ngamma\tdelta"
    "\x00epsilon\x1f"
    "\x7f"
    "\x80"
    "\x9f"
    "omega"
)

result = module.safe_text(value)

print("OUTPUT REPR:", repr(result))

assert result == "alphabetagammadeltaepsilonomega", repr(result)

print("C0 CONTROL CHARACTERS: PASS")
print("DEL CHARACTER: PASS")
print("C1 CONTROL CHARACTERS: PASS")
print("CONTROL CHARACTER FILTER: PASS")
PY
