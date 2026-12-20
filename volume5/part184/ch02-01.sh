# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 184 — Chapter 2: Executor Input
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 -c '
import subprocess, json

exe = "/usr/local/libexec/firewall-executor"
cases = [
    ("unknown_action", {"action":"block"}),
    ("status_extra_field", {"action":"status","extra":True}),
    ("dry_run_extra_field", {"action":"dry_run","ip":"8.8.8.8","ttl":60,"extra":True}),
    ("dry_run_private_ip", {"action":"dry_run","ip":"192.168.1.1","ttl":60}),
    ("dry_run_ttl_bool", {"action":"dry_run","ip":"8.8.8.8","ttl":True}),
    ("lookup_missing_digest", {"action":"lookup","operation_id":"00000000-0000-0000-0000-000000000001"}),
    ("authorize_extra_field", {"action":"authorize","token":"x","extra":True}),
    ("expire_extra_field", {"action":"expire","extra":True}),
]
for name, request in cases:
    p = subprocess.run([exe], input=json.dumps(request).encode(), capture_output=True, timeout=5)
    print(name + "=" + str(p.returncode) + ":" + p.stdout.decode().strip())

raw_cases = [
    ("duplicate_key", b"{\"action\":\"status\",\"action\":\"expire\"}"),
    ("malformed_json", b"{invalid"),
    ("non_object", b"[]"),
    ("invalid_action_type", b"{\"action\":1}"),
]
for name, raw in raw_cases:
    p = subprocess.run([exe], input=raw, capture_output=True, timeout=5)
    print(name + "=" + str(p.returncode) + ":" + p.stdout.decode().strip())

p = subprocess.run([exe, "unexpected"], input=b"{}", capture_output=True, timeout=5)
print("argv_rejection=" + str(p.returncode) + ":" + p.stdout.decode().strip())

p = subprocess.run([exe], input=b" " * 4097, capture_output=True, timeout=5)
print("oversized_input=" + str(p.returncode) + ":" + p.stdout.decode().strip())
'
