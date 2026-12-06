# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check dependencies on external test libraries
# Changes: none

grep -R -n --include='test_*.py' -E '^(import|from) (pytest|pytest_asyncio|anyio|respx|freezegun|httpx_mock|faker|hypothesis)' /var/tmp/ai-defense-manager-shadow/tests
