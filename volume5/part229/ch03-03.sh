# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 3: Fixing the Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

python3 -c "import ast,pathlib; files=['app/core/config.py','app/services/firewall_authorization_transport.py','tests/test_firewall_authorization_transport.py']; [(ast.parse(pathlib.Path(f).read_text()),print(f+': syntax OK')) for f in files]"
