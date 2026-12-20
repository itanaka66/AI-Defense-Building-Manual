# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.3 API Users and Roles (RBAC)
# Run on: security-core VM 220 (root)
# Script 9 of chapter 5 in this part

python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/ossec/api/configuration/security/rbac.db?mode=ro",uri=True); tables=("policies","roles_policies","roles_rules","rules"); [(print("\n"+t+":\n"+"\n".join(f"{r[1]} ({r[2]})" for r in c.execute("PRAGMA table_info("+t+")")))) for t in tables]; c.close()'
