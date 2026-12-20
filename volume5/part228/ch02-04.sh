# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 228 — Chapter 2: Production Executor Tests
# Run on: LXC401
# Script 4 of chapter 2 in this part

PYTHONPATH=/usr/local/libexec/firewall-executor-test:/usr/local/libexec python3 -m unittest discover -s /usr/local/libexec/firewall-executor-test -p 'test_executor_production_inspect.py' -v
