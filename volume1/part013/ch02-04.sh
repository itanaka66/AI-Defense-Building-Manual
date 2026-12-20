# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.3 The Role Mapping
# Run on: security-core VM 220 (root)
# Script 4 of chapter 2 in this part

cat > /root/ai_defense_alerts_mapping.yml <<'YAML'
_meta:
  type: "rolesmapping"
  config_version: 2

ai_defense_alerts_read:
  reserved: false
  backend_roles: []
  hosts: []
  users:
    - "ai-defense-reader"
YAML
chmod 600 /root/ai_defense_alerts_mapping.yml
