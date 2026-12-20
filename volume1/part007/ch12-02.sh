# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 12: Reprocessing Duplicates and Failed State Saves
# Section: 12.3 A Failed State Save Combined with a Retry
# Run on: security-core VM 220 (root)
# Script 2 of chapter 12 in this part

cat > /tmp/test_step330_31e.py <<'PY'
import importlib.util
import io
import json
import os
import tempfile
from contextlib import contextmanager
from pathlib import Path
from unittest.mock import patch

import psycopg

spec = importlib.util.spec_from_file_location(
    "collector_step330_31e",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)


class FakeConnection:
    def __init__(self):
        self.ids = set()
        self.insert_count = 0

    @contextmanager
    def transaction(self):
        yield

    def execute(self, sql, event):
        event_id = event["event_id"]

        if event_id in self.ids:
            raise psycopg.errors.UniqueViolation(
                "duplicate event_id"
            )

        self.ids.add(event_id)
        self.insert_count += 1


with tempfile.TemporaryDirectory(
    prefix="step330-31e-"
) as temp_dir:

    # Use a temporary area; do not touch the production state file.
    c.STATE_FILE = Path(temp_dir) / "state.json"

    connection = FakeConnection()
    event = {"event_id": "step330-31e-test-event"}

    original_extract = c.extract_event
    c.extract_event = lambda alert: event

    line = b'{"id":"step330-31e-test-event"}\n'
    stream = io.BytesIO(line)

    try:
        # Create the initial state.
        c.save_state(12345, 0)
        assert c.load_state() == (12345, 0)
        print("PASS: initial state")

        # First DB insert.
        c.process_line(connection, line)
        assert connection.insert_count == 1
        assert len(connection.ids) == 1
        print("PASS: first DB insert")

        # Make the first fsync fail on purpose.
        real_fsync = os.fsync
        fsync_calls = {"count": 0}

        def fail_first_fsync(fd):
            fsync_calls["count"] += 1
            if fsync_calls["count"] == 1:
                raise OSError("simulated fsync failure")
            return real_fsync(fd)

        try:
            with patch.object(c.os, "fsync", fail_first_fsync):
                c.save_state(12345, len(line))
            raise AssertionError("expected fsync failure")
        except OSError:
            pass

        # The old state must be kept.
        assert c.load_state() == (12345, 0)
        print("PASS: failed state save preserves old state")

        # Rewind the read position as the Collector does.
        stream.seek(0)
        assert stream.tell() == 0
        print("PASS: input position rewound")

        # Reprocess the same event. It is skipped as a duplicate.
        retry_line = stream.readline()
        c.process_line(connection, retry_line)

        assert connection.insert_count == 1
        assert len(connection.ids) == 1
        print("PASS: duplicate retry skipped")

        # Saving the state on retry succeeds.
        c.save_state(12345, stream.tell())

        saved = c.load_state()
        assert saved == (12345, len(line))
        print("PASS: state saved after retry")

        # No temporary file must remain.
        leftovers = list(Path(temp_dir).glob(".state-*"))
        assert leftovers == []
        print("PASS: no temporary state files")

    finally:
        c.extract_event = original_extract

print("PASS: STEP330-31E ALL TESTS")
PY

python3 /tmp/test_step330_31e.py
