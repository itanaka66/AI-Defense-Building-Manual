# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 4: Why the LXC 109 Backup Failed
# Section: 4.3 TrueNAS ACLs and the NFS Share
# Run on: pve
# Script 4 of chapter 4 in this part

echo "===== FETCH TRUENAS NFS SHARES ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -o /tmp/truenas-nfs-shares.json \
  -w 'HTTP_STATUS=%{http_code}\nCONTENT_TYPE=%{content_type}\n' \
  'https://192.168.0.254/api/v2.0/sharing/nfs'

echo
echo "===== PARSE NFS SHARE CONFIGURATION ====="
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/tmp/truenas-nfs-shares.json")
try:
    data = json.loads(p.read_text())
    print("RESPONSE_TYPE:", type(data).__name__)
    if isinstance(data, list):
        print("SHARE_COUNT:", len(data))
        for item in data:
            if "/mnt/backup" in str(item.get("path", "")):
                print(json.dumps(item, indent=2, ensure_ascii=False))
    else:
        print(json.dumps(data, indent=2, ensure_ascii=False))
except Exception as e:
    print("JSON_PARSE_ERROR:", e)
    print(p.read_text(errors="replace")[:4000])
PY

echo
echo "===== VERIFY NFS EXPORT ====="
showmount -e 192.168.0.254

echo
echo "===== CURRENT DUMP DIRECTORY PERMISSIONS ====="
stat -c '%A %a %U:%G uid=%u gid=%g %n' /mnt/pve/backup/dump
