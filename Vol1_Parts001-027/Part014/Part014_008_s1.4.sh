python3 -c 'import secrets,pathlib,os; p=pathlib.Path("/etc/ai-defense-relay/api.token"); p.write_text(secrets.token_urlsafe(48)+"\n"); os.chmod(p,0o600); print("RELAY_TOKEN_CREATED; mode=600")'
