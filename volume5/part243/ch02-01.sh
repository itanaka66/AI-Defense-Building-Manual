# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 243 — Chapter 2: Test SSH
# Run on: VM 230
# Script 1 of chapter 2 in this part

python3 - <<'PY'
import json
import subprocess

args = [
    "/usr/bin/ssh", "-T",
    "-i", "/etc/ai-defense-manager/credentials/firewall-executor-test_ed25519",
    "-o", "BatchMode=yes",
    "-o", "IdentitiesOnly=yes",
    "-o", "StrictHostKeyChecking=yes",
    "-o", "UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts",
    "-o", "ConnectTimeout=5",
    "-o", "ClearAllForwardings=yes",
    "firewall-executor-test@192.168.0.250",
]
result = subprocess.run(
    args,
    input=json.dumps({"action": "status"}).encode(),
    stdout=subprocess.PIPE,
    stderr=subprocess.PIPE,
    timeout=15,
)
print("returncode=", result.returncode)
print("stdout=", result.stdout.decode(errors="replace"))
print("stderr=", result.stderr.decode(errors="replace"))
if result.returncode != 0:
    raise SystemExit(result.returncode)
PY
