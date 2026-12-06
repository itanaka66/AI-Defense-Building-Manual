python3 - <<'PY'
import logging

logging.disable(logging.CRITICAL)

events = []

class FakeHandle:
    def close(self):
        events.append("handle.close")
        raise OSError("simulated")

class FakeConnection:
    def close(self):
        events.append("connection.close")

handle = FakeHandle()
connection = FakeConnection()

try:
    try:
        handle.close()
    except Exception as error:
        events.append(f"handle.error:{type(error).__name__}")

    if connection is not None:
        try:
            connection.close()
        except Exception as error:
            events.append(f"connection.error:{type(error).__name__}")

    assert events == [
        "handle.close",
        "handle.error:OSError",
        "connection.close",
    ]

    print("HANDLE CLOSE FAILURE: PASS")
    print("CONNECTION CLOSE STILL EXECUTED: PASS")
finally:
    logging.disable(logging.NOTSET)
PY
