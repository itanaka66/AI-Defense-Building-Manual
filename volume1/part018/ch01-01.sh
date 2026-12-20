# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 1: Checking the Current State
# Section: 1.1 PostgreSQL Settings
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from app.core.config import settings

print("POSTGRES_HOST:", settings.postgres_host or "NOT_CONFIGURED")
print("POSTGRES_PORT:", settings.postgres_port)
print("POSTGRES_DATABASE:", settings.postgres_database or "NOT_CONFIGURED")
print("POSTGRES_CONFIG_CHECK_OK")
PY
