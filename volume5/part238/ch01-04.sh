# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 238 — Chapter 1: Reproducing the Gap
# Run on: LXC401
# Script 4 of chapter 1 in this part

cd /usr/local/libexec/firewall-executor-test && sudo env PYTHONPATH=/usr/local/libexec:/usr/local/libexec/firewall-executor-test /usr/bin/python3 -m unittest -v test_firewall_inspect_snapshot.TestFirewallInspectSnapshot.test_untagged_rule_referencing_dynamic_set_is_rejected
