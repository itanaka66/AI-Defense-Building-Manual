# Run on: ai-defense-manager VM
# Run as: root
# Purpose: record the hashes of the authentication files fixed this time
# Changes: none (read-only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

sha256sum \
  app/core/api_auth.py \
  tests/test_api_auth.py
