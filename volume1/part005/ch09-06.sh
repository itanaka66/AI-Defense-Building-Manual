# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 9: Fixing the Startup Processing
# Section: 9.3 Startup That Errs on the Safe Side
# Run on: security-core VM 220 (root)
# Script 6 of chapter 9 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

start = source.index("def open_initial_file(state):\n")
end = source.index("\ndef safe_open_current_alert_file():\n", start)

replacement = '''def open_initial_file(state):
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

    # First check whether the saved inode is still the current file.
    handle = ALERT_FILE.open("rb")
    try:
        actual_stat = os.fstat(handle.fileno())
        if actual_stat.st_ino == old_inode:
            handle.seek(min(old_offset, actual_stat.st_size))
            logging.info("Resuming current alert file")
            return handle, actual_stat.st_ino
    except Exception:
        handle.close()
        raise

    handle.close()

    # The current file changed. Resume only if the previous inode
    # can be located and verified. Never silently skip its remaining data.
    old_path = find_inode_file(old_inode)

    if old_path is None:
        raise RuntimeError(
            "Previous alert file cannot be located; refusing unsafe resume"
        )

    handle = None
    try:
        handle = old_path.open("rb")
        actual_stat = os.fstat(handle.fileno())

        if actual_stat.st_ino != old_inode:
            raise RuntimeError(
                "Previous alert file inode changed; refusing unsafe resume"
            )

        handle.seek(min(old_offset, actual_stat.st_size))
        logging.info("Resuming previous rotated alert file")
        return handle, actual_stat.st_ino

    except Exception:
        if handle is not None:
            try:
                handle.close()
            except OSError:
                pass
        raise

'''
path.write_text(source[:start] + replacement + source[end:], encoding="utf-8")
print("PASS: open_initial_file replaced")
PY

python3 -m py_compile /tmp/wazuh-collector-hardening-test.py

sha256sum /tmp/wazuh-collector-hardening-test.py
