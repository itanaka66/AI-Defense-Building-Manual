# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 100 — Chapter 2: The Mock Execution Adapter
# Section: 2.1 Building It
# Run on: VM 230
# Script 1 of chapter 2 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
cd "$SHADOW"

cat > app/services/mock_execution_adapter.py <<'PY'
"""Side-effect-free execution adapter for isolated testing."""

from ipaddress import ip_address


SUPPORTED_ACTIONS = frozenset({
    "notify",
    "collect_evidence",
    "temporary_block_ip",
})


def simulate_action(
    action_type: str,
    target_ip: str | None = None,
    ttl_seconds: int | None = None,
) -> dict:
    """Validate an action and return a simulation result only."""

    if action_type not in SUPPORTED_ACTIONS:
        raise ValueError("Unsupported action type")

    if action_type == "temporary_block_ip":
        if not isinstance(target_ip, str):
            raise ValueError("IP blocking requires a target IP")

        try:
            parsed_ip = ip_address(target_ip)
        except ValueError as exc:
            raise ValueError("Invalid target IP") from exc

        if not parsed_ip.is_global:
            raise ValueError("Target IP must be globally routable")

        if isinstance(ttl_seconds, bool) or not isinstance(ttl_seconds, int):
            raise ValueError("IP blocking requires an integer TTL")

        if not 1 <= ttl_seconds <= 900:
            raise ValueError("TTL must be between 1 and 900 seconds")

    elif target_ip is not None or ttl_seconds is not None:
        raise ValueError("Non-blocking actions cannot contain IP or TTL")

    return {
        "outcome": "simulated",
        "simulated": True,
        "action_type": action_type,
        "external_action_performed": False,
    }
PY

cat > tests/test_mock_execution_adapter.py <<'PY'
import pytest

from app.services.mock_execution_adapter import simulate_action


@pytest.mark.parametrize(
    "action",
    ["notify", "collect_evidence", "temporary_block_ip"],
)
def test_supported_actions_return_simulation_only(action):
    kwargs = (
        {"target_ip": "8.8.8.8", "ttl_seconds": 300}
        if action == "temporary_block_ip"
        else {}
    )

    result = simulate_action(action, **kwargs)

    assert result["outcome"] == "simulated"
    assert result["simulated"] is True
    assert result["external_action_performed"] is False
    assert result["action_type"] == action
    assert "succeeded" not in result


@pytest.mark.parametrize(
    "kwargs",
    [
        {"target_ip": "127.0.0.1", "ttl_seconds": 300},
        {"target_ip": "8.8.8.8", "ttl_seconds": 0},
        {"target_ip": "8.8.8.8", "ttl_seconds": 901},
        {"target_ip": "8.8.8.8", "ttl_seconds": True},
        {"target_ip": "invalid", "ttl_seconds": 300},
    ],
)
def test_invalid_block_parameters_are_rejected(kwargs):
    with pytest.raises(ValueError):
        simulate_action("temporary_block_ip", **kwargs)


def test_non_block_action_rejects_ip_metadata():
    with pytest.raises(ValueError):
        simulate_action("notify", target_ip="8.8.8.8")


def test_unknown_action_is_rejected():
    with pytest.raises(ValueError):
        simulate_action("execute_shell_command")


def test_block_requires_target_ip():
    with pytest.raises(ValueError):
        simulate_action("temporary_block_ip", ttl_seconds=300)
PY

echo "===== SHADOW MOCK ADAPTER TESTS ====="
runuser -u ai-defense -- \
  env PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python -m pytest -q \
  "$SHADOW/tests/test_mock_execution_adapter.py"
