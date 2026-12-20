# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 109 — Chapter 2: The Analysis APIs
# Section: 2.2 Tests of /api/v1/analysis
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_analysis_identity_api.py
# Purpose: fix the consistency of evidence_event_ids and rerun the API integration test
# Changes: 1 shadow test file only

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_analysis_identity_api.py")
source = path.read_text()

source = source.replace(
    "from pathlib import Path\n",
    "from pathlib import Path\nfrom uuid import uuid4\n",
)

source = source.replace(
    '''        proposal = AIAnalysisProposal(
            summary="API identity test",
            severity="low",
            confidence=0.5,
            evidence_event_ids=[],
''',
    '''        event_id = uuid4()
        proposal = AIAnalysisProposal(
            summary="API identity test",
            severity="low",
            confidence=0.5,
            evidence_event_ids=[event_id],
''',
)

source = source.replace(
    '''                    "events": [{
                        "source": "internal",
''',
    '''                    "events": [{
                        "event_id": str(event_id),
                        "source": "internal",
''',
)

path.write_text(source)
print("ANALYSIS_IDENTITY_TEST_EVIDENCE_FIXED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_analysis_identity_api -v
