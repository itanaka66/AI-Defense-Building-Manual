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
