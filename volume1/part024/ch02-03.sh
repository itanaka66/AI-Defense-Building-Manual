# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 2: Reading the Security Plugin's Code
# Section: 2.1 The Plugin Files
# Run on: security-core VM 220 (root)
# Script 3 of chapter 2 in this part

python3 - <<'PY'
from zipfile import ZipFile

path = "/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar"
keywords = ("audit", "compliance", "indexhandler", "indexmanager", "logsink", "logwriter")

with ZipFile(path) as jar:
    matches = [
        name for name in jar.namelist()
        if any(word in name.lower().replace("_", "") for word in keywords)
    ]

print("MATCH_COUNT:", len(matches))
for name in matches[:80]:
    print(name)
PY
