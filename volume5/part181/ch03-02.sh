# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 181 — Chapter 3: Adjusting the Tests
# Section: 3.2 Matching the Response Expiry
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()
old = "\"expires_at\": 200,\n        \"request_digest\": DIGEST,"
new = "\"expires_at\": 1797033900,\n        \"request_digest\": DIGEST,"
if s.count(old) != 1:
    raise SystemExit(f"ABORT: valid_response occurrence mismatch: {s.count(old)}")
s = s.replace(old, new, 1)
start = s.index("    def test_sends_exact_stored_token_without_shell")
end = s.index("    @patch.object(transport.subprocess, \"run\")", start)
section = s[start:end]
old_call = "stdout=valid_response(),"
if section.count(old_call) != 1:
    raise SystemExit(f"ABORT: success test fixture mismatch: {section.count(old_call)}")
section = section.replace(old_call, "stdout=valid_response(expires_at=200),", 1)
p.write_text(s[:start] + section + s[end:])
print("UPDATED: response verifier restored; SSH success fixture specialized")
'
