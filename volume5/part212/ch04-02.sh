# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 212 — Chapter 4: Unblocking with a Lock
# Run on: LXC401
# Script 2 of chapter 4 in this part

unshare --net python3 - <<'PY'
import importlib.util
import multiprocessing
import subprocess

path = "/usr/local/libexec/firewall-executor-test/firewall_nftables.py"
spec = importlib.util.spec_from_file_location("firewall_nftables", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

baseline = (
    "add table inet filter\n"
    "add chain inet filter input { type filter hook input priority 0; policy drop; }\n"
    "add rule inet filter input ct state established,related accept\n"
)
subprocess.run([m.NFT, "-f", "-"], input=baseline, text=True, capture_output=True, check=True)
m.run_nft(m.build_install_batch({
    "installed": False,
    "set_present": False,
    "rule_present": False,
    "rule_handle": None,
}))

m.block_ip("8.8.8.8", 120)
result = m.unblock_ip("8.8.8.8")
assert result == {"present": False, "expires_ms": None}
print("EXPLICIT_UNBLOCK: PASS")

try:
    m.unblock_ip("8.8.8.8")
except m.FirewallError as exc:
    assert str(exc) == "block_not_found"
    print("MISSING_UNBLOCK_REJECTED: PASS")
else:
    raise AssertionError("missing_unblock_was_accepted")

ctx = multiprocessing.get_context("fork")
start = ctx.Event()
queue = ctx.Queue()

def add_worker():
    start.wait()
    try:
        queue.put(("ADD", m.block_ip("9.9.9.9", 90)))
    except Exception as exc:
        queue.put(("ADD_ERROR", type(exc).__name__ + ":" + str(exc)))

def remove_worker():
    start.wait()
    try:
        queue.put(("REMOVE", m.unblock_ip("9.9.9.9")))
    except m.FirewallError as exc:
        queue.put(("REMOVE_REJECTED", str(exc)))
    except Exception as exc:
        queue.put(("REMOVE_ERROR", type(exc).__name__ + ":" + str(exc)))

workers = [
    ctx.Process(target=add_worker),
    ctx.Process(target=remove_worker),
]
for process in workers:
    process.start()
start.set()

results = [queue.get(timeout=15) for _ in workers]
for process in workers:
    process.join(15)
    if process.is_alive():
        process.terminate()
        process.join()
    assert process.exitcode == 0, ("worker_exit", process.exitcode)

print("ADD_REMOVE_CONCURRENT_RESULTS:", results)
assert sum(item[0] == "ADD" for item in results) == 1
assert not any(item[0].endswith("_ERROR") for item in results)
assert all(
    item[0] in ("ADD", "REMOVE", "REMOVE_REJECTED")
    for item in results
)
print("SHARED_LOCK_SERIALIZATION: PASS")

final = m.inspect_block_details("9.9.9.9")
print("FINAL_STATE:", final)
assert final == {"present": False, "expires_ms": None} or final["present"] is True
print("FINAL_STATE_VALID: PASS")
print("TEST_NAMESPACE_ONLY: true")
PY
