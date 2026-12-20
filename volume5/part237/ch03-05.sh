# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 237 — Chapter 3: The Upper Bound of the Remaining Time
# Run on: LXC401
# Script 5 of chapter 3 in this part

cd /usr/local/libexec/firewall-executor-test && sudo env PYTHONPATH=/usr/local/libexec:/usr/local/libexec/firewall-executor-test /usr/bin/python3 -m unittest -v test_firewall_inspect_snapshot.TestFirewallInspectSnapshot.test_element_expiry_greater_than_timeout_is_rejected
