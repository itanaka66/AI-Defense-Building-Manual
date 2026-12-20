# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 4: The Analysis API
# Section: 4.1 The Request Schema
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/schemas/wazuh.py && ./venv/bin/python -c 'from app.schemas.wazuh import WazuhAnalysisRequest; r=WazuhAnalysisRequest(); print(r.model_dump()); print("WAZUH_ANALYSIS_SCHEMA_OK")'
