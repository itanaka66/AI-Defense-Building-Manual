set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== PHASE 2: RESPONSE CONVERSION ====="
python3 - <<'PY'
from pathlib import Path

path = Path("app/schemas/security_analysis_response.py")
source = path.read_text()
source = source.replace(
    "from uuid import UUID\n",
    "from uuid import UUID\nfrom typing import Any\n",
)
source = source.replace(
    "class SecurityAnalysisResponse(BaseModel):\n"
    "    model_config = ConfigDict(extra=\"forbid\")\n\n"
    "    proposal: AIAnalysisProposal\n"
    "    correlation: IncidentCorrelationResponse\n"
    "    policy_decision: DefensePolicyDecisionResponse\n",
    """class SecurityAnalysisResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    proposal: AIAnalysisProposal
    correlation: IncidentCorrelationResponse
    policy_decision: DefensePolicyDecisionResponse

    @classmethod
    def from_result(cls, result: Any) -> "SecurityAnalysisResponse":
        correlation = IncidentCorrelationResponse(
            clusters=[
                IncidentClusterResponse(
                    agent_id=cluster.agent_id,
                    event_category=cluster.event_category,
                    event_ids=list(cluster.event_ids),
                    started_at=cluster.started_at,
                    ended_at=cluster.ended_at,
                )
                for cluster in result.correlation.clusters
            ],
            uncorrelated_event_ids=list(
                result.correlation.uncorrelated_event_ids
            ),
        )
        policy_decision = DefensePolicyDecisionResponse(
            allowed=result.policy_decision.allowed,
            reason=result.policy_decision.reason,
            action_proposal=result.policy_decision.action_proposal,
        )
        return cls(
            proposal=result.proposal,
            correlation=correlation,
            policy_decision=policy_decision,
        )
""",
)
path.write_text(source)
PY

echo "===== PHASE 2: ANALYSIS API ====="
cat > app/api/analysis.py <<'PY'
import asyncio
import sqlite3

from fastapi import APIRouter, Depends, HTTPException

from app.agents.incident_correlation import IncidentCorrelationError
from app.agents.security_analysis_orchestrator import SecurityAnalysisOrchestrator
from app.agents.threat_analysis import ThreatAnalysisError
from app.core.api_auth import require_scope
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_analysis_response import SecurityAnalysisResponse
from app.services.ai_analysis import AIAnalysisError
from app.services.analysis_history import save_analysis

router = APIRouter(prefix="/api/v1", tags=["AI Analysis"])


@router.post(
    "/analysis",
    response_model=SecurityAnalysisResponse,
    dependencies=[Depends(require_scope("analyze"))],
)
async def create_analysis(
    request: AIAnalysisRequest,
) -> SecurityAnalysisResponse:
    try:
        result = await SecurityAnalysisOrchestrator().analyze(request)
    except (AIAnalysisError, ThreatAnalysisError) as exc:
        raise HTTPException(
            status_code=502,
            detail="AI analysis failed or returned an invalid response",
        ) from exc
    except IncidentCorrelationError as exc:
        raise HTTPException(
            status_code=422,
            detail="Security events failed correlation validation",
        ) from exc

    try:
        await asyncio.to_thread(
            save_analysis,
            request,
            result.proposal,
            result.policy_decision,
        )
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Analysis succeeded but history could not be saved",
        ) from exc
    except (TypeError, ValueError) as exc:
        raise HTTPException(
            status_code=500,
            detail="Analysis completed but policy-safe history validation failed",
        ) from exc

    return SecurityAnalysisResponse.from_result(result)
PY

echo "===== PHASE 2: WAZUH API ====="
cat > app/api/wazuh.py <<'PY'
import asyncio
import sqlite3

from fastapi import APIRouter, Depends, HTTPException, Query

from app.agents.incident_correlation import IncidentCorrelationError
from app.agents.security_analysis_orchestrator import SecurityAnalysisOrchestrator
from app.agents.threat_analysis import ThreatAnalysisError
from app.core.api_auth import require_scope
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent
from app.schemas.security_analysis_response import SecurityAnalysisResponse
from app.schemas.wazuh import WazuhAnalysisRequest
from app.services.ai_analysis import AIAnalysisError
from app.services.analysis_history import save_analysis
from app.services.wazuh_relay import WazuhRelayError, fetch_wazuh_events

router = APIRouter(prefix="/api/v1/wazuh", tags=["Wazuh"])


@router.get(
    "/events",
    response_model=list[SecurityEvent],
    dependencies=[Depends(require_scope("read"))],
)
async def get_wazuh_events(
    limit: int = Query(default=50, ge=1, le=100),
    since_minutes: int = Query(default=60, ge=1, le=1440),
) -> list[SecurityEvent]:
    try:
        return await fetch_wazuh_events(
            limit=limit,
            since_minutes=since_minutes,
        )
    except WazuhRelayError as exc:
        raise HTTPException(
            status_code=502,
            detail="Wazuh alert retrieval or validation failed",
        ) from exc


@router.post(
    "/analyze",
    response_model=SecurityAnalysisResponse,
    dependencies=[Depends(require_scope("analyze"))],
)
async def analyze_wazuh_events(
    request: WazuhAnalysisRequest,
) -> SecurityAnalysisResponse:
    try:
        events = await fetch_wazuh_events(
            limit=request.limit,
            since_minutes=request.since_minutes,
        )

        if not events:
            raise HTTPException(
                status_code=404,
                detail="No Wazuh alerts found in the requested time range",
            )

        analysis_request = AIAnalysisRequest(
            events=events,
            analysis_context=request.analysis_context,
            requested_language=request.requested_language,
        )

        result = await SecurityAnalysisOrchestrator().analyze(analysis_request)

    except WazuhRelayError as exc:
        raise HTTPException(
            status_code=502,
            detail="Wazuh alert retrieval or validation failed",
        ) from exc
    except (AIAnalysisError, ThreatAnalysisError) as exc:
        raise HTTPException(
            status_code=502,
            detail="AI analysis failed or returned an invalid response",
        ) from exc
    except IncidentCorrelationError as exc:
        raise HTTPException(
            status_code=422,
            detail="Security events failed correlation validation",
        ) from exc

    try:
        await asyncio.to_thread(
            save_analysis,
            analysis_request,
            result.proposal,
            result.policy_decision,
        )
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Analysis succeeded but history could not be saved",
        ) from exc
    except (TypeError, ValueError) as exc:
        raise HTTPException(
            status_code=500,
            detail="Analysis completed but policy-safe history validation failed",
        ) from exc

    return SecurityAnalysisResponse.from_result(result)
PY

echo "===== PHASE 2: API TESTS ====="
cat > tests/test_security_analysis_api.py <<'PY'
import unittest
from datetime import datetime, timezone
from types import SimpleNamespace
from unittest.mock import AsyncMock, patch
from uuid import uuid4

from fastapi import HTTPException

from app.agents.incident_correlation import (
    IncidentCorrelationError,
    IncidentCorrelationResult,
)
from app.agents.security_analysis_orchestrator import SecurityAnalysisResult
from app.agents.threat_analysis import ThreatAnalysisError
from app.schemas.action import ActionProposal, ActionType
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent
from app.schemas.wazuh import WazuhAnalysisRequest
from app.api.analysis import create_analysis
from app.api.wazuh import analyze_wazuh_events


def make_event():
    return SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=datetime.now(timezone.utc),
        severity="high",
        event_summary="test event",
        agent_id="agent-test",
        event_category="authentication",
    )


def make_result(event_id, request_id):
    proposal = AIAnalysisProposal(
        summary="Test analysis",
        severity="high",
        confidence=0.95,
        evidence_event_ids=[event_id],
        recommended_action=RecommendedAction.NOTIFY,
        reasoning="Test reasoning",
    )
    action = ActionProposal(
        source_analysis_id=request_id,
        action_type=ActionType.NOTIFY,
        evidence_event_ids=[event_id],
        requires_human_approval=True,
    )
    return SecurityAnalysisResult(
        proposal=proposal,
        correlation=IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(event_id,),
        ),
        policy_decision=SimpleNamespace(
            allowed=True,
            reason="Policy permits notification",
            action_proposal=action,
        ),
    )


class TestSecurityAnalysisAPI(unittest.IsolatedAsyncioTestCase):
    async def test_analysis_api_returns_policy_and_correlation(self):
        event = make_event()
        request = SimpleNamespace(events=[event], request_id=uuid4())
        result = make_result(event.event_id, request.request_id)
        orchestrator = SimpleNamespace(analyze=AsyncMock(return_value=result))

        with (
            patch(
                "app.api.analysis.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch(
                "app.api.analysis.asyncio.to_thread",
                new=AsyncMock(return_value="history-id"),
            ),
            patch("app.api.analysis.save_analysis") as save,
        ):
            response = await create_analysis(request)

        self.assertTrue(response.policy_decision.allowed)
        self.assertEqual(
            response.policy_decision.reason,
            "Policy permits notification",
        )
        self.assertEqual(
            response.policy_decision.action_proposal.action_type,
            ActionType.NOTIFY,
        )
        self.assertEqual(
            response.correlation.uncorrelated_event_ids,
            [event.event_id],
        )
        save.assert_not_called()

    async def test_analysis_api_maps_correlation_error_to_422(self):
        request = SimpleNamespace(events=[], request_id=uuid4())
        orchestrator = SimpleNamespace(
            analyze=AsyncMock(
                side_effect=IncidentCorrelationError("invalid events")
            )
        )

        with patch(
            "app.api.analysis.SecurityAnalysisOrchestrator",
            return_value=orchestrator,
        ):
            with self.assertRaises(HTTPException) as raised:
                await create_analysis(request)

        self.assertEqual(raised.exception.status_code, 422)

    async def test_wazuh_api_returns_policy_and_correlation(self):
        event = make_event()
        request = WazuhAnalysisRequest(
            limit=10,
            since_minutes=30,
            requested_language="ja",
        )
        result = make_result(event.event_id, uuid4())
        orchestrator = SimpleNamespace(analyze=AsyncMock(return_value=result))

        with (
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch(
                "app.api.wazuh.asyncio.to_thread",
                new=AsyncMock(return_value="history-id"),
            ),
        ):
            response = await analyze_wazuh_events(request)

        self.assertTrue(response.policy_decision.allowed)
        self.assertEqual(
            response.policy_decision.reason,
            "Policy permits notification",
        )
        self.assertEqual(len(response.correlation.uncorrelated_event_ids), 1)

    async def test_wazuh_api_maps_threat_error_to_502(self):
        event = make_event()
        request = WazuhAnalysisRequest(limit=10, since_minutes=30)
        orchestrator = SimpleNamespace(
            analyze=AsyncMock(
                side_effect=ThreatAnalysisError("invalid proposal")
            )
        )

        with (
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
        ):
            with self.assertRaises(HTTPException) as raised:
                await analyze_wazuh_events(request)

        self.assertEqual(raised.exception.status_code, 502)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== PHASE 2: STATIC CHECKS ====="
"$ROOT/venv/bin/python" -m py_compile \
  app/schemas/security_analysis_response.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  tests/test_security_analysis_api.py

echo "===== PHASE 2: API TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_security_analysis_api -v

echo "===== PHASE 2: FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo "===== PHASE 2: ROUTER RESPONSE MODEL CHECK ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
from app.main import app

for route in app.routes:
    if getattr(route, "path", None) in {
        "/api/v1/analysis",
        "/api/v1/wazuh/analyze",
    }:
        print(
            route.path,
            route.methods,
            route.response_model.__name__,
        )
PY

echo "===== PHASE 2: FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/schemas/security_analysis_response.py \
  app/services/analysis_history.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  tests/test_analysis_history_policy.py \
  tests/test_security_analysis_api.py

echo "PHASE_2_COMPLETE"
