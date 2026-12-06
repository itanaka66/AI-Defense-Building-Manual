cd /opt/ai-defense-manager

echo "===== VM230: TOKEN LIFECYCLE API INSPECTION ====="

./venv/bin/python - <<'PY'
import inspect
import app.services.api_tokens as tokens

for name in ("issue_token", "verify_token", "revoke_token", "list_tokens"):
    fn = getattr(tokens, name)
    print(f"\n--- {name}{inspect.signature(fn)} ---")
    print(inspect.getsource(fn))

print("\nPRODUCTION_DATABASE_ACCESSED=NO")
print("TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY
