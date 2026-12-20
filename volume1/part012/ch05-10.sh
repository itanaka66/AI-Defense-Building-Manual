# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.3 API Users and Roles (RBAC)
# Run on: security-core VM 220 (root)
# Script 10 of chapter 5 in this part

python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/ossec/api/configuration/security/rbac.db?mode=ro",uri=True); print("\n".join(r[0] for r in c.execute("SELECT name FROM roles ORDER BY name"))); c.close()'
