python3 - <<'PY'
from pathlib import Path

p = Path("/tmp/wazuh-collector-hardening-test.py")
s = p.read_text()

old1 = '''                except FileNotFoundError:
                    handle.seek(line_start)
                    time.sleep(POLL_INTERVAL)
                    continue
'''

new1 = '''                except OSError as error:
                    handle.seek(line_start)
                    logging.error(
                        "Failed to stat alerts.json: %s",
                        type(error).__name__,
                    )
                    time.sleep(POLL_INTERVAL)
                    continue
'''

old2 = '''                except FileNotFoundError:
                    time.sleep(POLL_INTERVAL)
                    continue
'''

new2 = '''                except OSError as error:
                    logging.error(
                        "Failed to stat alerts.json: %s",
                        type(error).__name__,
                    )
                    time.sleep(POLL_INTERVAL)
                    continue
'''

if s.count(old1) != 1 or s.count(old2) != 1:
    raise SystemExit("ABORT: target block count mismatch")

s = s.replace(old1, new1, 1)
s = s.replace(old2, new2, 1)
p.write_text(s)

print("STAT ERROR HANDLING FIX: PASS")
PY
