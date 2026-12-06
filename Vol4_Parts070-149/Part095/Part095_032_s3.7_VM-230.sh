echo "===== PYTHON DEPENDENCY CONSISTENCY ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m pip check

echo
echo "===== CORE PACKAGE VERSIONS ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from importlib.metadata import version, PackageNotFoundError

for package in (
    "fastapi",
    "starlette",
    "pydantic",
    "pydantic-settings",
    "uvicorn",
    "httpx",
):
    try:
        print(f"{package}: {version(package)}")
    except PackageNotFoundError:
        print(f"{package}: NOT_INSTALLED")
PY

echo
echo "===== REQUIREMENTS LOCK REFERENCES ====="
grep -nEi '^(fastapi|starlette|pydantic|pydantic-settings|uvicorn|httpx)([=<>!~; ]|$)' \
  /opt/ai-defense-manager/requirements.lock || true
