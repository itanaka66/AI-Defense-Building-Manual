# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 3: Setting the Size Limit
# Section: 3.2 Adding the Configuration File
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== VM230: APPLY JOURNALD RETENTION CONFIGURATION ====="

python3 - <<'PY'
import os
from pathlib import Path

directory = Path("/etc/systemd/journald.conf.d")
target = directory / "60-ai-defense-retention.conf"

os.makedirs(directory, mode=0o755, exist_ok=True)

content = (
    "[Journal]\n"
    "SystemMaxUse=512M\n"
    "SystemKeepFree=2G\n"
    "SystemMaxFileSize=64M\n"
)

fd = os.open(
    target,
    os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW,
    0o644,
)

try:
    os.write(fd, content.encode())
    os.fsync(fd)
    os.fchown(fd, 0, 0)
    os.fchmod(fd, 0o644)
finally:
    os.close(fd)

dirfd = os.open(directory, os.O_RDONLY | os.O_DIRECTORY)
try:
    os.fsync(dirfd)
finally:
    os.close(dirfd)

print("CONFIGURATION_CREATED=YES")
print(f"PATH={target}")
PY

echo
echo "--- 1. Configuration file ---"
stat -c '%A %U:%G %n' \
  /etc/systemd/journald.conf.d/60-ai-defense-retention.conf

cat /etc/systemd/journald.conf.d/60-ai-defense-retention.conf

echo
echo "--- 2. Effective configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^(SystemMaxUse|SystemKeepFree|SystemMaxFileSize)=' || true

echo
echo "--- 3. Journald runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID

echo
echo "CONFIGURATION_ADDED=YES"
echo "JOURNAL_VACUUMED=NO"
echo "JOURNALD_RESTARTED=NO"
echo "JOURNALD_RELOADED=NO"
