# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 1: Audit Log Settings
# Section: 1.2 audit.yml
# Run on: security-core VM 220 (root)
# Script 6 of chapter 1 in this part

python3 - <<'PY'
import yaml

path = "/etc/wazuh-indexer/opensearch-security/audit.yml"

with open(path, encoding="utf-8") as f:
    data = yaml.safe_load(f) or {}

config = data.get("config", {})
audit = config.get("audit", {})
compliance = config.get("compliance", {})

print("AUDIT_ENABLED:", config.get("enabled"))
print("AUDIT_CONFIG_KEYS:", sorted(audit.keys()))
print("AUDIT_OUTPUT_TYPE:", audit.get("type", "NOT_EXPLICITLY_CONFIGURED"))
print("COMPLIANCE_ENABLED:", compliance.get("enabled"))
print("INTERNAL_CONFIG_AUDIT:", compliance.get("internal_config"))
PY
