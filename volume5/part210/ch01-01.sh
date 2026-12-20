# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 210 — Chapter 1: Looking Up the Registered Right
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && sudo -u ai-defense ./venv/bin/python - <<'PY'
import json
import subprocess

key = "/etc/ai-defense-manager/credentials/firewall-executor-test_ed25519"
known_hosts = "/etc/ai-defense-manager/credentials/firewall-executor_known_hosts"
destination = "firewall-executor-test@192.168.0.250"
operation_id = "d826ff97-5b0e-4fe5-b9e2-a77801feef80"
request_digest = "456f42f5de8ea0f2894d7b3cac5b0e22d1d497a53ac1fb0c491a8b8204932a42"

base = [
    "/usr/bin/ssh", "-T",
    "-i", key,
    "-o", "BatchMode=yes",
    "-o", "IdentitiesOnly=yes",
    "-o", "StrictHostKeyChecking=yes",
    "-o", "UserKnownHostsFile=" + known_hosts,
    "-o", "ConnectTimeout=5",
    "-o", "ClearAllForwardings=yes",
    destination,
]

for action in ("lookup", "claim_lookup"):
    request = {
        "action": action,
        "operation_id": operation_id,
        "request_digest": request_digest,
    }
    result = subprocess.run(
        base,
        input=json.dumps(request, separators=(",", ":")) + "\n",
        text=True,
        capture_output=True,
        timeout=15,
        check=False,
    )
    print(action + "_returncode:", result.returncode)
    print(action + "_stdout:", result.stdout.strip())
    print(action + "_stderr:", result.stderr.strip())
    if result.returncode != 0:
        raise SystemExit(action + " failed; stopping without retry")
    response = json.loads(result.stdout)
    if response.get("ok") is not True:
        raise SystemExit(action + " was not confirmed successful")
    if response.get("request_digest") != request_digest:
        raise SystemExit(action + " digest mismatch")
    if response.get("operation_id") != operation_id:
        raise SystemExit(action + " operation_id mismatch")
    if response.get("mutated", response.get("database_mutated", False)):
        raise SystemExit(action + " unexpectedly reports database mutation")
    if response.get("firewall_mutated", False):
        raise SystemExit(action + " unexpectedly reports firewall mutation")

print("remote_authorization_and_claim_lookup: VERIFIED")
print("database_mutated: false")
print("firewall_mutated: false")
PY
