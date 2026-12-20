# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 236 — Chapter 1: Comment Type
# Run on: LXC401
# Script 3 of chapter 1 in this part

cd /usr/local/libexec/firewall-executor-test && sudo env PYTHONPATH=/usr/local/libexec:/usr/local/libexec/firewall-executor-test /usr/bin/python3 -m unittest -v test_firewall_inspect_snapshot.TestFirewallInspectSnapshot.test_non_string_rule_comment_is_rejected
