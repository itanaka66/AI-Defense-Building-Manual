# Run on: ai-defense-manager VM
# Run as: root
# Purpose: rerun the mock adapter boundary tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_mock_execution_adapter
