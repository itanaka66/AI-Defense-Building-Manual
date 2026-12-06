# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow execution_verification_service unit tests
# Purpose: regression test after fixing the principal judgment
# Test runs only: no source or DB changes

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_verification_service -v
