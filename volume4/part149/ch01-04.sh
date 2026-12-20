# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 1: Tests by Area
# Section: 1.4 Tokens, Principal IDs, Analysis History and Audit Logs
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: focused tests of authentication, permissions, principal separation and audit history
# Changes: none (test runs only)
cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/pytest -q tests/test_api_tokens.py tests/test_api_tokens_principal.py tests/test_api_token_cli.py tests/test_analysis_history_policy.py tests/test_security_analysis_api.py
