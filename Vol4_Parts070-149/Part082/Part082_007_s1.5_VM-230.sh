cd /opt/ai-defense-manager || exit 1

echo "===== TEST SOURCE: AUDIT ASSERTION ====="
nl -ba tests/test_api_tokens.py | sed -n '105,165p'

echo
echo "===== ALL REASON REFERENCES IN TOKEN TEST ====="
grep -n -C 2 "reason" tests/test_api_tokens.py
