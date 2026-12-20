# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 108 — Chapter 2: Approval
# Section: 2.1 The API
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow approval API and approval API integration tests
# Purpose: make the authenticated principal_id required in the approval API
# Changes: shadow only. Production source, DB and services are not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

api = Path("app/api/approvals.py")
source = api.read_text(encoding="utf-8")

replacements = [
    (
        "from fastapi import APIRouter, Depends, Header, HTTPException",
        "from fastapi import APIRouter, Depends, HTTPException",
    ),
    (
        "from app.core.api_auth import require_scope",
        "from app.core.api_auth import require_identity",
    ),
    (
        "    authorization: str | None,\n",
        "    identity: dict[str, str],\n",
    ),
    (
        "    actor = _actor(authorization)\n",
        "    actor = identity[\"token_id\"]\n",
    ),
    (
        '    dependencies=[Depends(require_scope("approve"))],\n',
        "",
    ),
    (
        '    authorization: str | None = Header(default=None, alias="Authorization"),\n',
        '    identity: dict[str, str] = Depends(require_identity("approve")),\n',
    ),
    (
        '    return await _decide(proposal_id, "approved", authorization, request)',
        '    return await _decide(proposal_id, "approved", identity, request)',
    ),
    (
        '    return await _decide(proposal_id, "rejected", authorization, request)',
        '    return await _decide(proposal_id, "rejected", identity, request)',
    ),
]

for old, new in replacements:
    if old not in source:
        raise SystemExit(f"EXPECTED_TEXT_NOT_FOUND: {old!r}")
    source = source.replace(old, new)

start = source.find("def _actor(")
if start < 0:
    raise SystemExit("ACTOR_FUNCTION_NOT_FOUND")
end = source.find("\n\nasync def _decide(", start)
if end < 0:
    raise SystemExit("ACTOR_FUNCTION_END_NOT_FOUND")
source = source[:start] + source[end + 2:]

api.write_text(source, encoding="utf-8")

tests = Path("tests/test_approval_integration.py")
test_source = tests.read_text(encoding="utf-8")

old = '''            "isolated-approval-test",
            {"approve"},
            1,
'''
new = '''            "isolated-approval-test",
            {"approve"},
            1,
            principal_id="approval-operator",
'''
if old not in test_source:
    raise SystemExit("APPROVAL_TOKEN_FIXTURE_NOT_FOUND")
test_source = test_source.replace(old, new, 1)

old = '''            "isolated-read-test",
            {"read"},
            1,
'''
new = '''            "isolated-read-test",
            {"read"},
            1,
            principal_id="read-only-operator",
'''
if old not in test_source:
    raise SystemExit("READ_TOKEN_FIXTURE_NOT_FOUND")
test_source = test_source.replace(old, new, 1)

tests.write_text(test_source, encoding="utf-8")

print("APPROVAL_API_IDENTITY_REQUIREMENT_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/api/approvals.py tests/test_approval_integration.py
