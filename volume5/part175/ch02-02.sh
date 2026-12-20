# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 2: The Expiry Function
# Section: 2.1 Adding It to the Recording Module
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 -m py_compile /usr/local/libexec/firewall_authorization_db.py /root/firewall-authorization-tests/test_lifecycle.py && python3 -m unittest discover -s /root/firewall-authorization-tests -p 'test_lifecycle.py' -v
