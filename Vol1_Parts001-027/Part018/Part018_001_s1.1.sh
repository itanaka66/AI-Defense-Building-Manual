cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from app.core.config import settings

print("POSTGRES_HOST:", settings.postgres_host or "NOT_CONFIGURED")
print("POSTGRES_PORT:", settings.postgres_port)
print("POSTGRES_DATABASE:", settings.postgres_database or "NOT_CONFIGURED")
print("POSTGRES_CONFIG_CHECK_OK")
PY
