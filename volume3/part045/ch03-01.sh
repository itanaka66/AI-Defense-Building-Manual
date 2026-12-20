# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 3: Repairing the Configuration File
# Section: 3.1 Saving a Copy and Repairing
# Run on: VM 220
# Script 1 of chapter 3 in this part

echo "===== WAZUH CONFIG BACKUP AND REPAIR ====="

python3 - <<'PY'
import os
import re
import stat
import shutil
import hashlib
import tempfile
import datetime
import xml.etree.ElementTree as ET

path = "/var/ossec/etc/ossec.conf"

with open(path, "rb") as f:
    original = f.read()

text = original.decode("utf-8")

opens = list(re.finditer(r"<ossec_config\s*>", text))
closes = list(re.finditer(r"</ossec_config\s*>", text))

if len(opens) != 2 or len(closes) != 2:
    raise SystemExit(
        f"ABORT: Expected exactly 2 config blocks; "
        f"found opens={len(opens)}, closes={len(closes)}"
    )

if not (
    opens[0].start() < closes[0].start()
    < opens[1].start() < closes[1].start()
):
    raise SystemExit("ABORT: Unexpected config block ordering")

if text[closes[1].end():].strip():
    raise SystemExit("ABORT: Unexpected content after second config block")

# Extract the contents of the second block, excluding its outer tags.
second_content = text[opens[1].end():closes[1].start()]

# Preserve the first block and insert the second block's contents
# immediately before the first block's closing tag.
repaired = (
    text[:closes[0].start()]
    + "\n"
    + second_content.strip("\n")
    + "\n"
    + text[closes[0].start():closes[0].end()]
    + text[closes[1].end():]
)

# Validate the complete XML before touching the original file.
root = ET.fromstring(repaired)

if root.tag != "ossec_config":
    raise SystemExit("ABORT: Unexpected XML root element")

localfiles = root.findall("localfile")
if len(localfiles) != 6:
    raise SystemExit(
        f"ABORT: Expected 6 localfile entries, found {len(localfiles)}"
    )

for i, entry in enumerate(localfiles, 1):
    print(
        f"VALIDATED LOCALFILE {i}: "
        f"FORMAT={entry.findtext('log_format')} "
        f"LOCATION={entry.findtext('location')}"
    )

# Create a timestamped backup before replacing the original.
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
backup = f"{path}.pre-repair-{stamp}"

shutil.copy2(path, backup)

before_hash = hashlib.sha256(original).hexdigest()
backup_hash = hashlib.sha256(open(backup, "rb").read()).hexdigest()

if before_hash != backup_hash:
    raise SystemExit("ABORT: Backup SHA256 does not match original")

# Write a temporary file in the same directory, preserving ownership
# and permissions, then atomically replace the original.
directory = os.path.dirname(path)
st = os.stat(path)

fd, temp_path = tempfile.mkstemp(prefix=".ossec.conf.repair.", dir=directory)

try:
    with os.fdopen(fd, "wb") as f:
        f.write(repaired.encode("utf-8"))
        f.flush()
        os.fsync(f.fileno())

    os.chmod(temp_path, stat.S_IMODE(st.st_mode))
    os.chown(temp_path, st.st_uid, st.st_gid)
    os.replace(temp_path, path)

except Exception:
    if os.path.exists(temp_path):
        os.unlink(temp_path)
    raise

# Re-read and verify the installed file.
with open(path, "rb") as f:
    installed = f.read()

installed_root = ET.fromstring(installed.decode("utf-8"))
installed_localfiles = installed_root.findall("localfile")

print()
print("===== REPAIR RESULT =====")
print("XML_PARSE=OK")
print(f"ROOT_ELEMENT={installed_root.tag}")
print(f"OSSEC_CONFIG_BLOCKS={len(re.findall(rb'<ossec_config\\s*>', installed))}")
print(f"LOCALFILE_COUNT={len(installed_localfiles)}")
print(f"BACKUP={backup}")
print(f"BACKUP_SHA256={backup_hash}")
print(f"REPAIRED_SHA256={hashlib.sha256(installed).hexdigest()}")
print(f"FILE_MODE={oct(stat.S_IMODE(os.stat(path).st_mode))}")
print("WAZUH_RESTART=NOT_PERFORMED")
PY

echo
echo "===== WAZUH SERVICE STATE (NO RESTART) ====="
systemctl is-active wazuh-manager
