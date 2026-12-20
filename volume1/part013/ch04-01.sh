# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 4: Confirming What Was Applied
# Section: 4.1 Are the Required Entries There?
# Run on: security-core VM 220 (root)
# Script 1 of chapter 4 in this part

python3 - <<'PY'
import json
import subprocess

base = "https://127.0.0.1:9200/_plugins/_security/api"
cert = "/etc/wazuh-indexer/certs/admin.pem"
key = "/etc/wazuh-indexer/certs/admin-key.pem"
ca = "/etc/wazuh-indexer/certs/root-ca.pem"

expected = {
    "roles": {
        "ai_defense_alerts_read",
        "manage_wazuh_index",
        "security_analytics_read_access",
    },
    "rolesmapping": {"ai_defense_alerts_read"},
    "internalusers": {"ai-defense-reader"},
}

for kind, required in expected.items():
    result = subprocess.run(
        ["curl", "-fsS", "--cacert", ca, "--cert", cert, "--key", key,
         f"{base}/{kind}"],
        capture_output=True, text=True
    )
    if result.returncode:
        raise SystemExit(f"{kind}: API_QUERY_FAILED: {result.stderr.strip()}")

    data = json.loads(result.stdout)
    names = set(data)
    missing = required - names
    print(
        f"{kind}: entries={len(names)}; "
        f"required_present={not missing}; "
        f"missing={sorted(missing)}"
    )
    if missing:
        raise SystemExit(f"{kind}: VALIDATION_FAILED")

print("SECURITY_CONFIG_VALIDATION_OK")
PY
