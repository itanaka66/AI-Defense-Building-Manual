# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 212 — Chapter 3: Blocking with a Lock
# Run on: LXC401
# Script 3 of chapter 3 in this part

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

def worker(start, queue, ttl):
    start.wait()
    try:
        result = m.block_ip("8.8.4.4", ttl)
        queue.put(("SUCCESS", result))
    except m.FirewallError as exc:
        queue.put(("REJECTED", str(exc)))
    except Exception as exc:
        queue.put(("ERROR", type(exc).__name__ + ":" + str(exc)))

ctx = multiprocessing.get_context("fork")
start = ctx.Event()
queue = ctx.Queue()
workers = [
    ctx.Process(target=worker, args=(start, queue, 60 + i))
    for i in range(4)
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

print("CONCURRENT_RESULTS:", results)
successes = [item for item in results if item[0] == "SUCCESS"]
rejections = [item for item in results if item == ("REJECTED", "block_already_exists")]
errors = [item for item in results if item[0] == "ERROR"]

assert len(successes) == 1, "expected_exactly_one_success"
assert len(rejections) == 3, "expected_three_duplicate_rejections"
assert not errors, "unexpected_worker_error"
print("SINGLE_WINNER: PASS")
print("THREE_DUPLICATES_REJECTED: PASS")

details = m.inspect_block_details("8.8.4.4")
print("FINAL_ELEMENT:", details)
assert details["present"] is True
print("FINAL_ELEMENT_PRESENT: PASS")

raw = m.inspect_set()
import json
state = json.loads(raw)
sets = [
    item["set"] for item in state["nftables"]
    if isinstance(item, dict) and isinstance(item.get("set"), dict)
    and item["set"].get("name") == "dynamic_block_v4"
]
assert len(sets) == 1
elements = sets[0].get("elem", [])
values = [
    entry["elem"]["val"] for entry in elements
    if isinstance(entry, dict) and isinstance(entry.get("elem"), dict)
]
assert values.count("8.8.4.4") == 1
print("EXACTLY_ONE_SET_ELEMENT: PASS")
print("TEST_NAMESPACE_ONLY: true")
PY
