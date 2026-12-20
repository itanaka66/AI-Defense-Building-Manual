# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 5: Configuration Management
# Section: 5.2 Checking Loading and Overriding
# Run on: VM 230 ai-defense-manager (root)
# Script 4 of chapter 5 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c "import sys; sys.path.insert(0, '/opt/ai-defense-manager'); from app.core.config import settings; print('CONFIG_OK'); print('APP:', settings.app_name); print('OLLAMA:', settings.ollama_base_url); print('API:', settings.api_host, settings.api_port); print('WAZUH:', settings.wazuh_base_url); print('POSTGRES:', settings.postgres_host)"
