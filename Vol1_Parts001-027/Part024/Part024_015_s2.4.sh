python3 - <<'PY'
from pathlib import Path

paths = [
    Path("/etc/wazuh-indexer/opensearch.yml"),
    Path("/usr/share/wazuh-indexer/config/opensearch.yml"),
]

for path in paths:
    print(f"\nFILE: {path}")
    print("EXISTS:", path.exists())
    if not path.exists():
        continue

    for number, line in enumerate(path.read_text(errors="replace").splitlines(), 1):
        stripped = line.strip()
        if "plugins.security.audit" in stripped:
            print(f"{number}: {stripped.split(':', 1)[0]}: [VALUE HIDDEN]")
PY
