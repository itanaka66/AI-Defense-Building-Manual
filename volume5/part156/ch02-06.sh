# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 156 — Chapter 2: Building the Module
# Section: 2.4 Fixing the Expiry Boundary
# Run on: LXC401
# Script 6 of chapter 2 in this part

grep -n -A3 -B2 'current >= token_expiry' /usr/local/libexec/firewall_authorization.py && python3 -c 'compile(open("/usr/local/libexec/firewall_authorization.py","rb").read(),"/usr/local/libexec/firewall_authorization.py","exec"); print("PYTHON_SYNTAX_OK")'
