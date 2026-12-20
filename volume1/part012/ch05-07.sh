# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.3 API Users and Roles (RBAC)
# Run on: security-core VM 220 (root)
# Script 7 of chapter 5 in this part

python3 -c 'import sqlite3; p="/var/ossec/api/configuration/security/rbac.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print("\n".join(r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" ORDER BY name"))); c.close()'
