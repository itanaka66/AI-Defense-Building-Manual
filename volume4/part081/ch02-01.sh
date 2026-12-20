# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 81 — Chapter 2: Building the Recovery API
# Section: 2.1 Implementing It
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY RECOVERY API IMPLEMENTATION ====="
python3 - <<'PY'
from pathlib import Path

root = Path("/opt/ai-defense-manager")

p = root / "app/services/api_tokens.py"
s = p.read_text()
old = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve"})'
new = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve", "recovery"})'
if old not in s:
    raise SystemExit("TOKEN_SCOPE_SOURCE_MISMATCH")
p.write_text(s.replace(old, new, 1))

p = root / "app/main.py"
s = p.read_text()
old = "from app.api.approvals import router as approvals_router"
new = old + "\nfrom app.api.recovery import router as recovery_router"
if old not in s or "recovery_router" in s:
    raise SystemExit("MAIN_IMPORT_SOURCE_MISMATCH")
s = s.replace(old, new, 1)
old = "app.include_router(approvals_router)"
new = old + "\napp.include_router(recovery_router)"
if old not in s:
    raise SystemExit("MAIN_ROUTER_SOURCE_MISMATCH")
p.write_text(s.replace(old, new, 1))

api = '''import sqlite3
import re
from typing import Literal
from uuid import UUID

from fastapi import APIRouter, Depends, Header, HTTPException
from pydantic import BaseModel, Field, StrictBool, field_validator

from app.core.api_auth import require_scope
from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
    resolve_execution_recovery_from_database,
)

router = APIRouter(prefix="/api/v1/recovery", tags=["Execution Recovery"])


class RecoveryResolutionRequest(BaseModel):
    resolution: Literal["succeeded", "failed", "cancelled"]
    reason: str = Field(min_length=1, max_length=1000)
    external_state_confirmed: StrictBool

    @field_validator("reason")
    @classmethod
    def validate_reason(cls, value):
        if not value.strip():
            raise ValueError("Reason must not be blank")
        if any(ord(char) < 32 and char not in "\\\\t" for char in value):
            raise ValueError("Reason contains control characters")
        return value


class RecoveryResolutionResponse(BaseModel):
    execution_id: UUID
    status: str
    recovery_actor: str
    completed_at: str


def _actor(authorization: str | None) -> str:
    if not authorization:
        raise HTTPException(status_code=401, detail="Bearer token required")

    scheme, separator, token = authorization.partition(" ")
    token_id, token_separator, _secret = token.partition(".")

    if (
        not separator
        or scheme.lower() != "bearer"
        or not token_separator
        or not token
        or token.strip() != token
        or not re.fullmatch(r"[0-9a-f]{32}", token_id)
        or not _secret
    ):
        raise HTTPException(
            status_code=401,
            detail="Invalid bearer authorization",
            headers={"WWW-Authenticate": "Bearer"},
        )

    return token_id


@router.post(
    "/{execution_id}/resolve",
    response_model=RecoveryResolutionResponse,
    dependencies=[Depends(require_scope("recovery"))],
)
async def resolve_recovery(
    execution_id: UUID,
    request: RecoveryResolutionRequest,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    actor = _actor(authorization)

    if request.external_state_confirmed is not True:
        raise HTTPException(
            status_code=422,
            detail="External state confirmation is required",
        )

    try:
        result = resolve_execution_recovery_from_database(
            str(execution_id),
            actor,
            request.resolution,
            request.reason,
            request.external_state_confirmed,
        )
    except ExecutionConflictError as exc:
        raise HTTPException(
            status_code=409,
            detail="Execution recovery state has changed",
        ) from exc
    except ExecutionIntegrityError as exc:
        message = str(exc)
        if message == "Execution record not found":
            raise HTTPException(
                status_code=404,
                detail="Execution record not found",
            ) from exc
        if message == "Recovery must be performed by a different operator":
            raise HTTPException(
                status_code=403,
                detail="Recovery requires a different operator",
            ) from exc
        raise HTTPException(
            status_code=500,
            detail="Recovery record integrity failure",
        ) from exc
    except ValueError as exc:
        raise HTTPException(
            status_code=422,
            detail="Invalid recovery request",
        ) from exc
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Recovery service unavailable",
        ) from exc

    return RecoveryResolutionResponse(**result)
'''
p = root / "app/api/recovery.py"
if p.exists():
    raise SystemExit("RECOVERY_API_ALREADY_EXISTS")
p.write_text(api)

p = root / "tests/test_api_tokens.py"
s = p.read_text()
old = 'self.assertIn("read,analyze,approve", result.stdout)'
new = 'self.assertIn("recovery", result.stdout)'
if old not in s:
    raise SystemExit("TOKEN_TEST_SOURCE_MISMATCH")
p.write_text(s.replace(old, new, 1))

test = '''import unittest
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
)


class TestRecoveryHTTP(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()

    def setUp(self):
        self.execution_id = str(uuid4())
        self.token_id = "b" * 32
        self.authorization = f"Bearer {self.token_id}.test-secret"
        self.payload = {
            "resolution": "failed",
            "reason": "Independent operator verified external state",
            "external_state_confirmed": True,
        }

    def post(self, authorization=None, include_auth=True, payload=None):
        headers = {}
        if include_auth:
            headers["Authorization"] = authorization or self.authorization
        return self.client.post(
            f"/api/v1/recovery/{self.execution_id}/resolve",
            headers=headers,
            json=self.payload if payload is None else payload,
        )

    def test_recovery_route_requires_authentication(self):
        response = self.post(include_auth=False)
        self.assertEqual(response.status_code, 401)
        self.assertIn("WWW-Authenticate", response.headers)

    def test_recovery_route_rejects_invalid_token(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.post()
        self.assertEqual(response.status_code, 401)

    def test_recovery_route_requires_independent_recovery_scope(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ) as verify:
            response = self.post()
        self.assertEqual(response.status_code, 403)
        verify.assert_called_once_with(
            "b" * 32 + ".test-secret",
            "recovery",
        )

    def test_recovery_route_rejects_malformed_actor_token(self):
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(authorization="Bearer malformed-token")
        self.assertEqual(response.status_code, 401)

    def test_recovery_http_success_uses_authenticated_token_id_as_actor(self):
        result = {
            "execution_id": self.execution_id,
            "status": "failed",
            "recovery_actor": self.token_id,
            "completed_at": "2026-11-27T03:00:00+00:00",
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                return_value=result,
            ) as resolve,
        ):
            response = self.post()

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["recovery_actor"], self.token_id)
        resolve.assert_called_once_with(
            self.execution_id,
            self.token_id,
            "failed",
            self.payload["reason"],
            True,
        )

    def test_recovery_actor_cannot_be_supplied_in_request_body(self):
        payload = dict(self.payload)
        payload["recovery_actor"] = "c" * 32
        result = {
            "execution_id": self.execution_id,
            "status": "failed",
            "recovery_actor": self.token_id,
            "completed_at": "2026-11-27T03:00:00+00:00",
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                return_value=result,
            ) as resolve,
        ):
            response = self.post(payload=payload)

        self.assertEqual(response.status_code, 200)
        self.assertEqual(resolve.call_args.args[1], self.token_id)

    def test_external_confirmation_must_be_true(self):
        payload = dict(self.payload)
        payload["external_state_confirmed"] = False
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(payload=payload)
        self.assertEqual(response.status_code, 422)

    def test_external_confirmation_rejects_string_coercion(self):
        payload = dict(self.payload)
        payload["external_state_confirmed"] = "true"
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(payload=payload)
        self.assertEqual(response.status_code, 422)

    def test_invalid_resolution_is_rejected(self):
        payload = dict(self.payload)
        payload["resolution"] = "pending"
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(payload=payload)
        self.assertEqual(response.status_code, 422)

    def test_blank_reason_is_rejected(self):
        payload = dict(self.payload)
        payload["reason"] = "   "
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(payload=payload)
        self.assertEqual(response.status_code, 422)

    def test_execution_conflict_returns_409(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                side_effect=ExecutionConflictError("conflict"),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 409)

    def test_missing_execution_returns_404(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                side_effect=ExecutionIntegrityError("Execution record not found"),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 404)

    def test_same_operator_is_rejected(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                side_effect=ExecutionIntegrityError(
                    "Recovery must be performed by a different operator"
                ),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 403)

    def test_database_unavailable_returns_503(self):
        import sqlite3

        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                side_effect=sqlite3.OperationalError("unavailable"),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 503)


if __name__ == "__main__":
    unittest.main()
'''
p = root / "tests/test_recovery_api.py"
if p.exists():
    raise SystemExit("RECOVERY_API_TEST_ALREADY_EXISTS")
p.write_text(test)

print("SOURCE_CHANGES=APPLIED")
print("FILES=app/api/recovery.py,app/services/api_tokens.py,app/main.py,tests/test_api_tokens.py,tests/test_recovery_api.py")
PY
if [ $? -ne 0 ]; then
    echo "SOURCE_EDIT_FAILED"
    exit 1
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile \
  app/api/recovery.py \
  app/services/api_tokens.py \
  app/main.py \
  tests/test_api_tokens.py \
  tests/test_recovery_api.py || exit 1

echo
echo "===== 3. RECOVERY API TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_recovery_api -v || exit 1

echo
echo "===== 4. TOKEN SCOPE TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_api_tokens -v || exit 1

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
