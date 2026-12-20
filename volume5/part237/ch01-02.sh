# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 237 — Chapter 1: Making the Test Data Match the Measured Form
# Run on: LXC401
# Script 2 of chapter 1 in this part

sudo sed -i 's/{"elem": {"val": IP, "expires": expires}}/{"elem": {"val": IP, "timeout": 120, "expires": expires}}/' /usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py
