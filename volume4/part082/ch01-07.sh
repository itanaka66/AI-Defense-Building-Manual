# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 1: Keeping Issuance and Revocation in the Audit Log
# Section: 1.5 Fixing It
# Run on: VM 230
# Script 7 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== TEST SOURCE: AUDIT ASSERTION ====="
nl -ba tests/test_api_tokens.py | sed -n '105,165p'

echo
echo "===== ALL REASON REFERENCES IN TOKEN TEST ====="
grep -n -C 2 "reason" tests/test_api_tokens.py
