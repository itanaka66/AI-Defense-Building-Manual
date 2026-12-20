# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 4: The prefix Container
# Run on: LXC401
# Script 5 of chapter 4 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); from firewall_nftables import inspect_snapshot; s=inspect_snapshot("8.8.8.8"); print(s); assert s["set_present"] is False and s["rule_present"] is False and s["effective_blocked"] is None and s["mutated"] is False; print("LIVE_PREFIX_VALIDATION_PASS")'
