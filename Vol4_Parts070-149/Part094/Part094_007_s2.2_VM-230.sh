cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_analysis_orchestrator \
  tests.test_security_analysis_api \
  tests.test_wazuh_api_edges
