# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 240 — Chapter 1: Copying the Signing Module
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager && sha256sum /tmp/firewall_inspect_signing.py.transfer && stat -c '%U:%G %a %s bytes' /tmp/firewall_inspect_signing.py.transfer && ./venv/bin/python -c 'import ast,pathlib; p=pathlib.Path("/tmp/firewall_inspect_signing.py.transfer"); ast.parse(p.read_text()); print("AST_PARSE_PASS")'
