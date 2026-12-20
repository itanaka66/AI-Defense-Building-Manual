# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 120 — Chapter 4: Tests as the Service User
# Run on: VM 230
# Script 3 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests as the ai-defense user)
# Purpose: re-verify the 2 fixed CLI tests
# Changes: only the shadow test DB

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens_cli.TestApiTokensCli.test_write_failure_revokes_issued_token \
  tests.test_api_tokens_cli.TestApiTokensCli.test_revoke_command -v
