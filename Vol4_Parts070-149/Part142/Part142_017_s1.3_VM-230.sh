# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where the API tests use the client
# Changes: none

grep -R -n --include='test_*.py' -E 'TestClient|ASGITransport|httpx\.Client|httpx\.AsyncClient' /opt/ai-defense-manager/tests
