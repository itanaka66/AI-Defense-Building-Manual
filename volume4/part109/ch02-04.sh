# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 109 — Chapter 2: The Analysis APIs
# Section: 2.2 Tests of /api/v1/analysis
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_analysis_identity_api.py
# Purpose: fix the async orchestrator mock and retest
# Changes: 1 shadow test file only

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_analysis_identity_api.py")
source = path.read_text()

source = source.replace(
    "from unittest.mock import patch",
    "from unittest.mock import AsyncMock, patch",
)

source = source.replace(
    '''            orchestrator.return_value.analyze.return_value = result
''',
    '''            orchestrator.return_value.analyze = AsyncMock(
                return_value=result
            )
''',
)

path.write_text(source)
print("ANALYSIS_IDENTITY_ASYNC_MOCK_FIXED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_analysis_identity_api -v
