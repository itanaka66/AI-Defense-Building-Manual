# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 236 — Chapter 3: Set References with Repeated @
# Run on: LXC401
# Script 2 of chapter 3 in this part

cd /usr/local/libexec/firewall-executor-test && sudo env PYTHONPATH=/usr/local/libexec:/usr/local/libexec/firewall-executor-test /usr/bin/python3 -m unittest -v test_firewall_inspect_snapshot.TestFirewallInspectSnapshot.test_dynamic_drop_rejects_multiple_at_prefixes
