# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 222 — Chapter 1: Changing inspect
# Run on: LXC401
# Script 2 of chapter 1 in this part

cd /usr/local/libexec/firewall-executor-test && python3 -m py_compile firewall-executor-test firewall_inspect_signing.py test_firewall_inspect_signing.py && python3 -m unittest -v test_firewall_inspect_signing
