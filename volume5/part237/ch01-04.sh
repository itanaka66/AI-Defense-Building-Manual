# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 237 — Chapter 1: Making the Test Data Match the Measured Form
# Run on: LXC401
# Script 4 of chapter 1 in this part

cd /usr/local/libexec/firewall-executor-test && sudo env PYTHONPATH=/usr/local/libexec:/usr/local/libexec/firewall-executor-test /usr/bin/python3 -m unittest -v test_firewall_inspect_snapshot
