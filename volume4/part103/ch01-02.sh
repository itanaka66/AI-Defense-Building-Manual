# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 103 — Chapter 1: Checking Input After Sanitization
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_verification_service.py
# Purpose: reject reasons and evidence references that are empty or altered after sanitization
# Changes: 1 shadow service file only. No production changes

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a app/services/execution_verification_service.py \
  app/services/execution_verification_service.py.pre-sanitizer-fix

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification_service.py")
source = path.read_text()

old_reason = '''    reason = sanitize_analysis_text(reason.strip(), 1000)

    if evidence_ref is not None:
'''
new_reason = '''    reason = sanitize_analysis_text(reason.strip(), 1000)
    if reason == "[REDACTED_EVENT]" or "[REDACTED_" in reason:
        raise ExecutionIntegrityError(
            "reason contains no usable explanation after sanitization"
        )

    if evidence_ref is not None:
'''
if source.count(old_reason) != 1:
    raise SystemExit("REASON_PATCH_TARGET_NOT_UNIQUE")

source = source.replace(old_reason, new_reason)

old_ref = '''        evidence_ref = sanitize_analysis_text(evidence_ref, 2048)

    evidence_sha256 = _validate_sha256(evidence_sha256)
'''
new_ref = '''        original_evidence_ref = evidence_ref
        evidence_ref = sanitize_analysis_text(evidence_ref, 2048)
        if evidence_ref != original_evidence_ref:
            raise ExecutionIntegrityError(
                "evidence_ref was modified by sanitization; use evidence_sha256"
            )

    evidence_sha256 = _validate_sha256(evidence_sha256)
'''
if source.count(old_ref) != 1:
    raise SystemExit("EVIDENCE_REF_PATCH_TARGET_NOT_UNIQUE")

source = source.replace(old_ref, new_ref)
path.write_text(source)
print("SHADOW_SERVICE_PATCHED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_verification_service.py

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_service -v
