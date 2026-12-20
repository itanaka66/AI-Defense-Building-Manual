# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 3: Judging the Installation State
# Section: 3.4 Fixing the Newlines
# Run on: LXC401
# Script 8 of chapter 3 in this part

python3 - <<'PY'
import importlib.util

path = "/usr/local/libexec/firewall-executor-test/firewall_nftables.py"
spec = importlib.util.spec_from_file_location("firewall_nftables", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

state = {
    "installed": False,
    "set_present": False,
    "rule_present": False,
    "rule_handle": None,
}
batch = m.build_install_batch(state)

assert batch.count("\n") == 2
assert batch.endswith("\n")
assert "\\n" not in batch
assert batch.splitlines()[0].startswith("add set inet filter dynamic_block_v4")
assert batch.splitlines()[1].startswith("insert rule inet filter input")
assert 'comment "ai-defense-dynamic-block"' in batch

print("LINE_COUNT: 2")
print("REAL_NEWLINES: PASS")
print("NO_LITERAL_BACKSLASH_N: PASS")
print("SET_COMMAND: PASS")
print("RULE_COMMAND: PASS")
print("REAL_NFTABLES_INVOKED: false")
PY
