python3 -c 'import secrets, pathlib, os; p=pathlib.Path("/root/ai-defense-reader.password"); p.write_text(secrets.token_urlsafe(48)+"\n"); os.chmod(p,0o600); print("PASSWORD_FILE_CREATED; mode=600")'
