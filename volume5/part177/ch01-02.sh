# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 177 — Chapter 1: The Module That Creates the Tables
# Section: 1.1 Creating the Module
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'import ast, pathlib, hashlib; p=pathlib.Path("app/services/firewall_lifecycle.py"); s=p.read_text(); ast.parse(s); print("PYTHON_SYNTAX: PASS"); print("LINES:",len(s.splitlines())); print("MODE:",oct(p.stat().st_mode & 0o777)); print("SHA256:",hashlib.sha256(p.read_bytes()).hexdigest()); print("DDL_TABLES:",[x for x in ("firewall_lifecycle","firewall_lifecycle_events") if x in s])'
