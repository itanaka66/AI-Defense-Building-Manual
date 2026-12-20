# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 221 — Chapter 4: Loading the Private Key Safely
# Run on: LXC401
# Script 5 of chapter 4 in this part

cd /usr/local/libexec/firewall-executor-test && python3 -m py_compile firewall_inspect_signing.py test_firewall_inspect_signing.py && /usr/bin/python3 -m unittest -v test_firewall_inspect_signing
