# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 3: Checking Handles and References
# Run on: LXC401
# Script 5 of chapter 3 in this part

python3 -c 'import sys,json; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); from firewall_nftables import inspect_snapshot; r=inspect_snapshot("8.8.8.8"); print(json.dumps(r,sort_keys=True)); assert r["set_present"] is False and r["rule_present"] is False and r["installed"] is False and r["effective_blocked"] is None and r["mutated"] is False; print("SNAPSHOT_REGRESSION_PASS")'
