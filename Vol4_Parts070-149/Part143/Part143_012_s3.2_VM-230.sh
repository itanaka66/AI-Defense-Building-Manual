# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the shadow-version Analysis History test against the production code
# Changes: none (uses a test-only in-memory DB)

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages:/var/tmp/ai-defense-manager-shadow /var/tmp/aidm-test-venv/bin/python -m pytest -q --tb=short /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py
