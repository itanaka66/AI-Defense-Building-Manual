# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the principal-aware test
# Changes: creates only a staging file in /var/tmp

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_approval_integration.py /var/tmp/test_approval_integration.production.py
