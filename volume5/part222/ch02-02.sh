# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 222 — Chapter 2: Integration Tests
# Run on: LXC401
# Script 2 of chapter 2 in this part

cd /usr/local/libexec/firewall-executor-test && python3 -m py_compile test_executor_inspect_integration.py && python3 -m unittest -v test_executor_inspect_integration
