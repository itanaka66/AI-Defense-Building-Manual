# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 3: Token Lifecycle Tests
# Section: 3.1 Approval Records and Tokens
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. API TOKEN TEST FILES ====="
find tests -maxdepth 1 -type f -name '*token*' -print

echo
echo "===== 2. TOKEN TEST CASES ====="
grep -nE '^    def test_|^    async def test_' tests/test_api_tokens.py 2>/dev/null || true

echo
echo "===== 3. TOKEN TEST IMPLEMENTATION ====="
if [ -f tests/test_api_tokens.py ]; then
    sed -n '1,340p' tests/test_api_tokens.py
fi

echo
echo "===== 4. TOKEN AUTH REFERENCES IN API TESTS ====="
grep -RInE 'verify_token|revok|expired|expires|approve|scope' \
    tests --include='test_*.py' | head -200

echo
echo "TOKEN_LIFECYCLE_TEST_REVIEW_COMPLETE"
