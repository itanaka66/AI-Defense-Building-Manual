# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 3: Assigning Principal IDs
# Section: 3.2 Assigning
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: assign the approved principal IDs to the production API tokens
# Changes: only the two target rows of api_tokens
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect(p); c.execute("BEGIN IMMEDIATE"); targets=[("ai-defense-client","ai-defense-client"),("ai-defense-approval-operator","ai-defense-approval-operator")]; results=[c.execute("UPDATE api_tokens SET principal_id=? WHERE name=? AND principal_id IS NULL",(principal,name)).rowcount for name,principal in targets]; print("UPDATED_ROWS:",results); assert results==[1,1],"Unexpected token state; transaction rolled back"; c.commit(); print("COMMIT: OK"); c.close()'
