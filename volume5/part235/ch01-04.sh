# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 235 — Chapter 1: Claim Boundary Tests
# Run on: LXC401
# Script 4 of chapter 1 in this part

cd /usr/local/libexec/firewall-executor-test && sudo env PYTHONPATH=/usr/local/libexec:/usr/local/libexec/firewall-executor-test /usr/bin/python3 -m unittest -v test_executor_production_inspect test_executor_inspect_integration test_firewall_inspect_snapshot test_firewall_inspect_signing
