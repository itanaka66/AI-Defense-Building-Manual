# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 4: The Structure of an Actual Rotation
# Section: 4.1 The Current State
# Run on: security-core VM 220 (root)
# Script 1 of chapter 4 in this part

echo "=== COLLECTOR STATE ==="
python3 - <<'PY'
import json
p = "/var/lib/wazuh-collector/state.json"
with open(p) as f:
    s = json.load(f)
print("saved_inode:", s.get("inode"))
print("saved_offset:", s.get("offset"))
PY

echo
echo "=== ALERT LOG FILES ==="
find /var/ossec/logs/alerts -maxdepth 1 -type f \
  -printf '%f | inode=%i | size=%s | mtime=%TY-%Tm-%Td %TH:%TM:%TS\n' \
  | sort

echo
echo "=== CURRENT ALERTS.JSON ==="
stat -c 'inode=%i size=%s bytes mtime=%y' \
  /var/ossec/logs/alerts/alerts.json
