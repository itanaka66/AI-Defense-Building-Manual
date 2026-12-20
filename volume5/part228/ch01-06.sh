# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 228 — Chapter 1: Unit Tests for the Reading Module
# Run on: LXC401
# Script 6 of chapter 1 in this part

PYTHONPATH=/usr/local/libexec python3 -m unittest discover -s /usr/local/libexec/firewall-executor-test -p 'test_executor_inspect_integration.py' -v
