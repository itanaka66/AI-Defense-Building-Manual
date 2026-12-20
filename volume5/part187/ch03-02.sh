# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 187 — Chapter 3: Putting mark_active in Place So That It Always Rejects
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 -m py_compile /usr/local/libexec/firewall_authorization_db.py && python3 -m unittest discover -s /root/firewall-authorization-tests -p 'test_execution_lifecycle.py' -v
