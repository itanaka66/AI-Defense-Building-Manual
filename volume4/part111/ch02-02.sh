# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 111 — Chapter 2: INSERT Triggers
# Section: 2.2 Adding Them to the Source
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add new INSERT constraint triggers to the shadow verification table
# Changes: shadow app/services/execution_verification.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification.py")
source = path.read_text()

anchor = """CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_no_update
"""
addition = """CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_require_principal
BEFORE INSERT ON execution_verifications
WHEN NEW.verifier_principal_id IS NULL
  OR length(trim(NEW.verifier_principal_id)) = 0
BEGIN
    SELECT RAISE(ABORT, 'verifier principal is required');
END;

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_valid_evidence_type
BEFORE INSERT ON execution_verifications
WHEN NEW.evidence_type NOT IN (
    'external_api', 'firewall_state', 'system_log',
    'mock_evidence', 'manual'
)
BEGIN
    SELECT RAISE(ABORT, 'unsupported evidence type');
END;

"""

if source.count(anchor) != 1:
    raise SystemExit("EXPECTED_ANCHOR_NOT_UNIQUE; NO_CHANGE")

if "trg_execution_verifications_require_principal" in source:
    raise SystemExit("PRINCIPAL_TRIGGER_ALREADY_EXISTS; NO_CHANGE")

if "trg_execution_verifications_valid_evidence_type" in source:
    raise SystemExit("EVIDENCE_TRIGGER_ALREADY_EXISTS; NO_CHANGE")

path.write_text(source.replace(anchor, addition + anchor, 1))
print("SHADOW_DDL_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_verification.py
