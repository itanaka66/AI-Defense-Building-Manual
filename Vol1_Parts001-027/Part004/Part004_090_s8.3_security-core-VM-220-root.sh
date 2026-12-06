python3 - <<'PY'
import importlib.util
import tempfile

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

with tempfile.TemporaryFile() as handle:
    huge = b"A" * (module.MAX_ALERT_LINE_BYTES + 300000)
    valid = b'{"rule":{"id":"100001"}}\n'

    handle.write(huge + b"\n" + valid)
    handle.seek(0)

    status, line, discarding = module.read_alert_line(handle)

    assert status == "discarding"
    assert discarding is True
    print("OVERSIZED DETECTION: PASS")

    chunks = 0
    while True:
        status, line, discarding = module.read_alert_line(
            handle,
            discarding=True,
        )
        chunks += 1

        if status == "oversized":
            break

        assert status == "discarding"
        assert line is None

    print(f"CHUNKED DISCARD: PASS ({chunks} chunks)")

    status, line, discarding = module.read_alert_line(handle)

    assert status == "line"
    assert line == valid
    assert discarding is False

    print("NEXT VALID LINE: PASS")

print("CHUNKED OVERSIZED LINE TEST: PASS")
PY
