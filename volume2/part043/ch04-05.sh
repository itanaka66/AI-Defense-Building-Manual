# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 4: Why the LXC 109 Backup Failed
# Section: 4.3 TrueNAS ACLs and the NFS Share
# Run on: pve
# Script 5 of chapter 4 in this part

echo "===== RAW TRUENAS NFS SHARE JSON ====="
python3 -m json.tool /tmp/truenas-nfs-shares.json

echo
echo "===== TOP-LEVEL KEYS AND PATH VALUES ====="
python3 - <<'PY'
import json
with open("/tmp/truenas-nfs-shares.json") as f:
    data = json.load(f)

for i, item in enumerate(data):
    print(f"ITEM {i}:")
    print("TYPE:", type(item).__name__)
    if isinstance(item, dict):
        print("KEYS:", list(item.keys()))
        for key, value in item.items():
            if "path" in key.lower() or "map" in key.lower() or "security" in key.lower():
                print(f"{key} = {value!r}")
PY
