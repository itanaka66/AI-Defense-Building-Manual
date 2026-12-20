# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 1: Tests by Area
# Section: 1.2 Defense Decisions, Correlation, Analysis Orchestration and the Analysis API
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: focused tests of action decisions, correlation, policy and the API
# Changes: none (test runs only)
cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/pytest -q tests/test_defense_policy_agent.py tests/test_incident_correlation_agent.py tests/test_security_analysis_orchestrator.py tests/test_security_analysis_api.py
