# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 228 — Chapter 3: Running Them Together
# Run on: LXC401
# Script 1 of chapter 3 in this part

PYTHONPATH=/usr/local/libexec/firewall-executor-test:/usr/local/libexec python3 -m unittest discover -s /usr/local/libexec/firewall-executor-test -p 'test_*.py' -v
