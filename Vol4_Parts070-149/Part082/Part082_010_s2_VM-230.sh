cd /opt/ai-defense-manager || exit 1

echo "===== 1. CLI TOKEN TEST COVERAGE ====="
grep -RInE 'write_token_file|TOKEN_FILE|TOKEN_ISSUED|KeyboardInterrupt|BaseException|revoke_token|issue_token' \
  tests --include='*.py'

echo
echo "===== 2. CLI EXCEPTION HANDLING ====="
grep -n -A18 -B8 'issue_token\|_write_token_file\|revoke_token' \
  app/cli/api_tokens.py

echo
echo "===== 3. TOKEN CLI TEST FILES ====="
find tests -maxdepth 2 -type f \
  \( -iname '*token*' -o -iname '*cli*' \) -print
