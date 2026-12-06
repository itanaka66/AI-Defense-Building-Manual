# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow execution verification API integration tests
# Purpose: confirm independent verification and rejection of self-verification based on the authenticated principal
# Test runs only: no source or DB changes

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_verification_api -v
