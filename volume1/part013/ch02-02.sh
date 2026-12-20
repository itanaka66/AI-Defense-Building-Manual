# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.2 The Role
# Run on: security-core VM 220 (root)
# Script 2 of chapter 2 in this part

cat > /root/ai_defense_alerts_read.yml <<'YAML'
_meta:
  type: "roles"
  config_version: 2

ai_defense_alerts_read:
  reserved: false
  hidden: false
  cluster_permissions: []
  index_permissions:
    - index_patterns:
        - "wazuh-alerts-4.x-*"
      dls: ""
      fls: []
      masked_fields: []
      allowed_actions:
        - "read"
  tenant_permissions: []
YAML
chmod 600 /root/ai_defense_alerts_read.yml
