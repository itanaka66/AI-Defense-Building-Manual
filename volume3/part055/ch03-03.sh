# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 3: Access Control and DoS Checks
# Section: 3.3 Preparing for High Request Volumes
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API RESOURCE AND DOS RESILIENCE AUDIT ====="

echo
echo "--- 1. Uvicorn startup arguments ---"
systemctl show ai-defense-manager.service -p ExecStart

echo
echo "--- 2. Request size and rate limiting references ---"
grep -RInE \
  'Content-Length|content-length|RequestSize|Body\(|max_body|rate.limit|slowapi|Limiter|Semaphore|asyncio\.Semaphore|timeout|concurrency|limit_concurrency|limit_max_requests' \
  app /etc/systemd/system/ai-defense-manager.service \
  --include='*.py' --include='*.service' 2>/dev/null || true

echo
echo "--- 3. API input constraints ---"
grep -RInE \
  'Field\(|Query\(|max_length|min_length|ge=|le=|max_items|list\[' \
  app/api app/schemas --include='*.py'

echo
echo "--- 4. Dependency versions ---"
./venv/bin/python - <<'PY'
from importlib.metadata import PackageNotFoundError, version

for package in ("fastapi", "starlette", "uvicorn", "pydantic", "httpx"):
    try:
        print(f"{package}={version(package)}")
    except PackageNotFoundError:
        print(f"{package}=NOT_INSTALLED")
PY

echo
echo "--- 5. Runtime limits ---"
systemctl show ai-defense-manager.service \
  -p MemoryMax -p TasksMax -p LimitNOFILE -p CPUQuota \
  -p TimeoutStartUSec -p TimeoutStopUSec

echo
echo "--- 6. Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
