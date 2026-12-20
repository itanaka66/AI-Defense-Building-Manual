# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 3: Judging the Installation State
# Section: 3.3 Requiring the State for the Install Command
# Run on: LXC401
# Script 6 of chapter 3 in this part

python3 - <<'PY'
import importlib.util

path = "/usr/local/libexec/firewall-executor-test/firewall_nftables.py"
spec = importlib.util.spec_from_file_location("firewall_nftables", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

clean = {"installed": False, "set_present": False, "rule_present": False, "rule_handle": None}
installed = {"installed": True, "set_present": True, "rule_present": True, "rule_handle": 21}
incomplete = {"installed": False, "set_present": True, "rule_present": False, "rule_handle": None}

try:
    m.build_install_batch()
    raise AssertionError("missing state accepted")
except m.FirewallError as exc:
    assert str(exc) == "installation_state_required"

batch = m.build_install_batch(clean)
assert "add set inet filter dynamic_block_v4" in batch
assert "insert rule inet filter input" in batch
assert "ai-defense-dynamic-block" in batch

for state in (installed, incomplete, {}):
    try:
        m.build_install_batch(state)
        raise AssertionError("unsafe state accepted")
    except m.FirewallError as exc:
        assert str(exc) == "installation_state_not_clean"

print("MISSING_STATE_REJECTED: PASS")
print("CLEAN_STATE_BATCH: PASS")
print("INSTALLED_STATE_REJECTED: PASS")
print("INCOMPLETE_STATE_REJECTED: PASS")
print("UNKNOWN_STATE_REJECTED: PASS")
print("REAL_NFTABLES_INVOKED: false")
PY
