# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 239 — Chapter 2: Fixing the Executor
# Run on: LXC401
# Script 6 of chapter 2 in this part

cd /usr/local/libexec/firewall-executor-test && sudo env PYTHONPATH=/usr/local/libexec:/usr/local/libexec/firewall-executor-test /usr/bin/python3 -m unittest discover -s . -p 'test_*.py'
