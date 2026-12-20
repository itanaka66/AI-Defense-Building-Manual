# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 5: Configuration Management
# Section: 5.3 Building It into main.py
# Run on: VM 230 ai-defense-manager (root)
# Script 9 of chapter 5 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c "import sys; sys.path.insert(0, '/opt/ai-defense-manager'); from app.main import app; from app.core.config import settings; print('APP_CONFIG_INTEGRATION_OK'); print('TITLE:', app.title); print('VERSION:', app.version); print('OLLAMA:', settings.ollama_base_url)"
