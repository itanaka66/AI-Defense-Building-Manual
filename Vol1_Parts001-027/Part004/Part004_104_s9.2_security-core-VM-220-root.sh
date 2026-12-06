python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = '''    if old_path is not None:
        handle = old_path.open("rb")
        actual_stat = os.fstat(handle.fileno())

        if actual_stat.st_ino == old_inode:
            handle.seek(min(old_offset, actual_stat.st_size))
            logging.info("Resuming previous alert file")
            return handle, actual_stat.st_ino

        handle.close()
        logging.warning(
            "Previous alert file changed while opening; using current file"
        )
'''

new = '''    if old_path is not None:
        handle = None
        try:
            handle = old_path.open("rb")
            actual_stat = os.fstat(handle.fileno())

            if actual_stat.st_ino == old_inode:
                handle.seek(min(old_offset, actual_stat.st_size))
                logging.info("Resuming previous alert file")
                return handle, actual_stat.st_ino

            handle.close()
            handle = None
            logging.warning(
                "Previous alert file changed while opening; using current file"
            )
        except Exception:
            if handle is not None:
                try:
                    handle.close()
                except OSError:
                    pass
            raise
'''

count = source.count(old)
if count != 1:
    raise SystemExit(
        f"ERROR: Expected exactly one target block, found {count}"
    )

path.write_text(source.replace(old, new), encoding="utf-8")
print("TEST COPY UPDATED: PASS")
print("TARGET BLOCK COUNT:", count)
PY
