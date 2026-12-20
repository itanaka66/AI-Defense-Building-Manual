# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 185 — Chapter 2: A Temporary Verify-Only Operation
# Section: 2.3 Invalid Input
# Run on: LXC401
# Script 4 of chapter 2 in this part

python3 -c '
import json, subprocess
exe = "/usr/local/libexec/firewall-executor"
tests = [
    ("missing_token", {"action": "verify_only"}),
    ("extra_field", {"action": "verify_only", "token": "x", "extra": 1}),
    ("invalid_token_type", {"action": "verify_only", "token": 123}),
    ("malformed_token", {"action": "verify_only", "token": "not-a-token"}),
]
for name, request in tests:
    r = subprocess.run([exe], input=json.dumps(request).encode(), capture_output=True, timeout=5)
    print(name + "=" + str(r.returncode) + ":" + r.stdout.decode().strip())
'
