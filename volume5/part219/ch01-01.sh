# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 1: Regression After Part 218
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); from firewall_nftables import inspect_snapshot; s=inspect_snapshot("8.8.8.8"); assert s["installed"] is False and s["set_present"] is False and s["rule_present"] is False and s["membership"] is False and s["effective_blocked"] is None and s["mutated"] is False; print("SNAPSHOT_REGRESSION_PASS"); print("snapshot_id:",s["snapshot_id"]); print("raw_sha256:",s["raw_sha256"]); print("installed:",s["installed"],"set:",s["set_present"],"rule:",s["rule_present"],"effective_blocked:",s["effective_blocked"],"mutated:",s["mutated"])'
