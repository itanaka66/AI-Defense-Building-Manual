cd /opt/ai-defense-manager || exit 1

./venv/bin/python - <<'PY'
import asyncio
from app.services.dependency_monitor import get_dependency_status

async def main():
    result = await get_dependency_status()
    print("===== LIVE DEPENDENCY STATUS =====")
    print("OVERALL:", result["status"])
    for name, item in result["dependencies"].items():
        print(
            f"{name}: status={item['status']} "
            f"code={item['code']} "
            f"latency_ms={item['latency_ms']}"
        )
    print("===== LIVE CHECK COMPLETE =====")

asyncio.run(main())
PY
