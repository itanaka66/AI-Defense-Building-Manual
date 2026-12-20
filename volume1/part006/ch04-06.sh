# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 4: The Structure of an Actual Rotation
# Section: 4.4 Compressed Archives and the Read Position
# Run on: security-core VM 220 (root)
# Script 6 of chapter 4 in this part

echo "=== COLLECTOR STATE (SAFE FIELDS ONLY) ==="
sudo -u wazuh-collector python3 - <<'PY'
import json

path = "/var/lib/wazuh-collector/state.json"

with open(path, "r", encoding="utf-8") as f:
    state = json.load(f)

print("saved_inode =", state.get("inode"))
print("saved_offset =", state.get("offset"))
PY

echo
echo "=== CURRENT AND ARCHIVED INODES ==="
stat -c 'inode=%i | size=%s | %n' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz
