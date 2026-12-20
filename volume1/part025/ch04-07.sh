# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 4: Setting It and Restarting
# Section: 4.3 Adding Two Lines
# Run on: security-core VM 220 (root)
# Script 7 of chapter 4 in this part

python3 - <<'PY'
import yaml

path = "/etc/wazuh-indexer/opensearch.yml"
with open(path, encoding="utf-8") as f:
    config = yaml.safe_load(f)

assert config["plugins.security.audit.type"] == "internal_opensearch"
assert config["plugins.security.audit.config.log_request_body"] is False

print("YAML_SYNTAX: OK")
print("AUDIT_TYPE: OK")
print("REQUEST_BODY_LOGGING: disabled")
PY
