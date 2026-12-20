# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.3 API Users and Roles (RBAC)
# Run on: security-core VM 220 (root)
# Script 11 of chapter 5 in this part

python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/ossec/api/configuration/security/rbac.db?mode=ro",uri=True); q="SELECT r.name,p.name,rp.level FROM roles r LEFT JOIN roles_policies rp ON rp.role_id=r.id LEFT JOIN policies p ON p.id=rp.policy_id WHERE r.name IN (\"readonly\",\"agents_readonly\") ORDER BY r.name,p.name"; print("role | policy | level"); [print(" | ".join(str(x) for x in row)) for row in c.execute(q)]; c.close()'
