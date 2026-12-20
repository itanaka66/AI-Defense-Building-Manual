# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 5: Configuration Management
# Section: 5.2 Checking Loading and Overriding
# Run on: VM 230 ai-defense-manager (root)
# Script 5 of chapter 5 in this part

runuser -u ai-defense -- env AIDM_API_PORT=8100 /opt/ai-defense-manager/venv/bin/python -c "import sys; sys.path.insert(0, '/opt/ai-defense-manager'); from app.core.config import Settings; s=Settings(); print('ENV_OVERRIDE_OK' if s.api_port == 8100 else 'ENV_OVERRIDE_FAILED'); print('TEST_PORT:', s.api_port)"
