# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 3: Building the Backup
# Section: 3.3 Owners of the WAL and SHM Files
# Run on: VM 230
# Script 8 of chapter 3 in this part

set -e
cd /opt/ai-defense-manager

echo "===== PATCH BACKUP SCRIPT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("/usr/local/sbin/ai-defense-db-backup")
s = p.read_text()

needle = """            source.close()
            source = None

            os.chmod(temp_path, 0o600)
"""
replacement = """            source.close()
            source = None

            # Restore SQLite sidecar ownership after this backup connection closes.
            import pwd
            import grp
            db_uid = pwd.getpwnam('ai-defense').pw_uid
            db_gid = grp.getgrnam('ai-defense').gr_gid
            for sidecar in (
                Path(str(SOURCE) + '-wal'),
                Path(str(SOURCE) + '-shm'),
            ):
                if sidecar.exists():
                    os.chown(sidecar, db_uid, db_gid)

            os.chmod(temp_path, 0o600)
"""

if needle not in s:
    raise SystemExit("PATCH_ABORTED: expected source-close block not found")
if "Restore SQLite sidecar ownership" in s:
    raise SystemExit("PATCH_ABORTED: patch already present")

p.write_text(s.replace(needle, replacement, 1))
PY

echo
echo "===== RESTORE EXISTING SIDECAR OWNERSHIP ====="
chown ai-defense:ai-defense \
  /opt/ai-defense-manager/data/ai-defense.db-shm \
  /opt/ai-defense-manager/data/ai-defense.db-wal

echo
echo "===== VERIFY SCRIPT AND OWNERSHIP ====="
grep -A15 -B3 "Restore SQLite sidecar ownership" \
  /usr/local/sbin/ai-defense-db-backup
stat -c '%A %a %U:%G %s %n' \
  /opt/ai-defense-manager/data/ai-defense.db*
