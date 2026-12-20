# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 1: Building the Monitoring Components
# Section: 1.4 Checking with Real Connections
# Run on: VM 230
# Script 8 of chapter 1 in this part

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
