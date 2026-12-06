# Run on: ai-defense-manager VM
# Run as: root (tests as the ai-defense user)
# Purpose: re-verify the 2 fixed CLI tests
# Changes: only the shadow test DB

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens_cli.TestApiTokensCli.test_write_failure_revokes_issued_token \
  tests.test_api_tokens_cli.TestApiTokensCli.test_revoke_command -v
