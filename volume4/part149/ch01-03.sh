# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 1: Tests by Area
# Section: 1.3 Execution Management, Timeout Monitoring, Approval and Recovery
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: focused tests of execution control, independent verification, approval and recovery
# Changes: none (test runs only)
cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/pytest -q tests/test_execution_gateway.py tests/test_execution_timeout_monitor.py tests/test_action_approval.py tests/test_action_approval_principal.py tests/test_approval_integration.py tests/test_recovery_api.py tests/test_recovery_api_principal.py
