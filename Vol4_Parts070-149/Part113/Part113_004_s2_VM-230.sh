# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the unit tests of the shadow dry-run service
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dry_run_service -v
