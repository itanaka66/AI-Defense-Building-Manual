# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 9: Fixing the Startup Processing
# Section: 9.1 Startup That Prefers the Current File
# Run on: security-core VM 220 (root)
# Script 2 of chapter 9 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text()

start = source.index("def find_inode_file(inode):")
end = source.index("def safe_open_current_alert_file():", start)

replacement = '''def find_inode_file(inode):
    try:
        entries = os.scandir(ALERT_DIR)
    except OSError as error:
        logging.warning(
            "Cannot scan alert directory for previous inode: %s",
            type(error).__name__,
        )
        return None

    with entries:
        for entry in entries:
            try:
                if entry.is_file(follow_symlinks=False):
                    if entry.inode() == inode:
                        return Path(entry.path)
            except OSError:
                continue

    return None


def open_initial_file(state):
    if state is None:
        handle = ALERT_FILE.open("rb")
        try:
            actual_stat = os.fstat(handle.fileno())
            handle.seek(0, os.SEEK_END)
            offset = handle.tell()
            save_state(actual_stat.st_ino, offset)
            logging.info("Initial start at current end of alerts.json")
            return handle, actual_stat.st_ino
        except Exception:
            handle.close()
            raise

    old_inode, old_offset = state

    # Prefer the current alerts.json. This avoids directory enumeration
    # when the saved inode is still the active file.
    handle = ALERT_FILE.open("rb")
    try:
        actual_stat = os.fstat(handle.fileno())
        if actual_stat.st_ino == old_inode:
            handle.seek(min(old_offset, actual_stat.st_size))
            logging.info("Resuming current alert file")
            return handle, actual_stat.st_ino
        handle.close()
        handle = None
    except Exception:
        if handle is not None:
            handle.close()
        raise

    # The active file changed. Try to resume the previous rotated file.
    old_path = find_inode_file(old_inode)

    if old_path is not None:
        handle = None
        try:
            handle = old_path.open("rb")
            actual_stat = os.fstat(handle.fileno())

            if actual_stat.st_ino == old_inode:
                handle.seek(min(old_offset, actual_stat.st_size))
                logging.info("Resuming previous rotated alert file")
                return handle, actual_stat.st_ino

            handle.close()
            handle = None
            logging.warning(
                "Previous rotated file changed while opening; using current file"
            )
        except Exception:
            if handle is not None:
                try:
                    handle.close()
                except OSError:
                    pass
            raise

    handle = ALERT_FILE.open("rb")
    try:
        actual_stat = os.fstat(handle.fileno())

        if actual_stat.st_ino == old_inode:
            handle.seek(min(old_offset, actual_stat.st_size))
        else:
            handle.seek(0)
            logging.warning(
                "Previous rotated alert file unavailable; replaying current file"
            )

        return handle, actual_stat.st_ino
    except Exception:
        handle.close()
        raise


'''

path.write_text(source[:start] + replacement + source[end:])
print("Patched test copy only:", path)
PY

python3 -m py_compile /tmp/wazuh-collector-hardening-test.py &&
sha256sum /tmp/wazuh-collector-hardening-test.py &&
sed -n '310,420p' /tmp/wazuh-collector-hardening-test.py
