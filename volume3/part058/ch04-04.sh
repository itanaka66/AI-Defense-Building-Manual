# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 4: Expiry, Listing and Write Failures
# Section: 4.3 When Writing Fails
# Run on: VM 230
# Script 4 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN FILE FAILURE CLEANUP SOURCE INSPECTION ====="

echo "--- _write_token_file ---"
sed -n '1,145p' app/cli/api_tokens.py

echo
echo "--- issue command exception handling ---"
grep -n -A75 -B15 'def _issue\|def main\|_write_token_file\|revoke_token' app/cli/api_tokens.py

echo
echo "--- Current source hash ---"
sha256sum app/cli/api_tokens.py

echo
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
