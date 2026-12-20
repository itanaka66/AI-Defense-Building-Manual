# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 1: Certificates and the Token
# Section: 1.4 The Bearer Token
# Run on: security-core VM 220 (root)
# Script 8 of chapter 1 in this part

python3 -c 'import secrets,pathlib,os; p=pathlib.Path("/etc/ai-defense-relay/api.token"); p.write_text(secrets.token_urlsafe(48)+"\n"); os.chmod(p,0o600); print("RELAY_TOKEN_CREATED; mode=600")'
