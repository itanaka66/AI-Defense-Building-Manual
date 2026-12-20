# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 9: Fixing the Startup Processing
# Section: 9.5 Placing the Candidate File and Checking as the Service User
# Run on: security-core VM 220 (root)
# Script 9 of chapter 9 in this part

sudo -u wazuh-collector /usr/bin/python3 - <<'PY'
import importlib.util
import importlib.machinery

path = "/usr/local/lib/wazuh-collector/collector.py.candidate"

loader = importlib.machinery.SourceFileLoader(
    "collector_candidate",
    path,
)
spec = importlib.util.spec_from_loader(loader.name, loader)

m = importlib.util.module_from_spec(spec)
loader.exec_module(m)

state = m.load_state()
assert state is not None, "collector state is missing"

saved_inode, saved_offset = state
handle, active_inode = m.open_initial_file(state)

try:
    actual_offset = handle.tell()

    assert active_inode == saved_inode, "inode mismatch"
    assert actual_offset == saved_offset, "offset mismatch"

    print("PASS: service user loaded state")
    print("PASS: service user opened alerts.json")
    print("PASS: saved inode matched current inode")
    print("PASS: saved offset restored")
    print("inode:", active_inode)
    print("offset:", actual_offset)
finally:
    handle.close()

print("ALL STEP324-24 TESTS PASSED")
PY
