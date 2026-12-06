echo "===== CURRENT ALERT FILE INODE ====="
stat -c 'inode=%i size=%s' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "===== COLLECTOR STATE ====="
python3 - <<'PY'
import json

path = "/var/lib/wazuh-collector/state.json"

with open(path, encoding="utf-8") as f:
    state = json.load(f)

print("State inode:", state["inode"])
print("State offset:", state["offset"])

import os
st = os.stat("/var/ossec/logs/alerts/alerts.json")
print("Current inode:", st.st_ino)
print("Current size:", st.st_size)
print("Offset within current file:", state["offset"] <= st.st_size)
PY
