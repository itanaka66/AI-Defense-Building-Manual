# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.5 Creating the Collector
# Run on: security-core VM 220 (root)
# Script 9 of chapter 8 in this part

cat > /usr/local/lib/wazuh-collector/collector.py <<'PY'
#!/usr/bin/python3

import os
import sys
import json
import time
import stat
import logging
import tempfile
import ipaddress
from datetime import datetime
from pathlib import Path

import psycopg
from psycopg.types.json import Jsonb


ALERT_FILE = Path("/var/ossec/logs/alerts/alerts.json")
ALERT_DIR = ALERT_FILE.parent
STATE_FILE = Path("/var/lib/wazuh-collector/state.json")
PGPASS_FILE = "/etc/wazuh-collector/.pgpass"

POLL_INTERVAL = 1.0

DB_CONFIG = {
    "host": "postgresql.neomedia.mydns.jp",
    "hostaddr": "192.168.0.151",
    "port": 5432,
    "dbname": "security_workbench",
    "user": "wazuh_collector",
    "sslmode": "verify-full",
    "sslrootcert": "/etc/ssl/certs/postgresql-server-ca.pem",
    "passfile": PGPASS_FILE,
    "connect_timeout": 10,
    "application_name": "wazuh-alert-collector",
}

INSERT_SQL = """
INSERT INTO incident.alert_events (
    event_id,
    event_timestamp,
    rule_id,
    rule_level,
    rule_description,
    agent_id,
    agent_name,
    manager_name,
    decoder_name,
    rule_groups,
    srcip,
    srcport,
    mitre
)
VALUES (
    %(event_id)s,
    %(event_timestamp)s,
    %(rule_id)s,
    %(rule_level)s,
    %(rule_description)s,
    %(agent_id)s,
    %(agent_name)s,
    %(manager_name)s,
    %(decoder_name)s,
    %(rule_groups)s,
    %(srcip)s,
    %(srcport)s,
    %(mitre)s
)
ON CONFLICT (event_id) DO NOTHING
"""

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    stream=sys.stdout,
)


def parse_timestamp(value):
    if not isinstance(value, str):
        raise ValueError("invalid timestamp")

    result = datetime.fromisoformat(
        value.replace("Z", "+00:00")
    )

    if result.tzinfo is None:
        raise ValueError("timestamp has no timezone")

    return result


def safe_integer(value, minimum, maximum):
    try:
        number = int(value)
        if minimum <= number <= maximum:
            return number
    except (TypeError, ValueError):
        pass
    return None


def safe_ip(value):
    if not isinstance(value, str):
        return None

    try:
        return str(ipaddress.ip_address(value))
    except ValueError:
        return None


def safe_text(value, limit=4096):
    if isinstance(value, str):
        return value[:limit]
    return None


def extract_event(alert):
    if not isinstance(alert, dict):
        return None

    rule = alert.get("rule")
    agent = alert.get("agent")
    manager = alert.get("manager")
    decoder = alert.get("decoder")
    data = alert.get("data")

    if not all(isinstance(x, dict) for x in
               (rule, agent, manager, decoder)):
        return None

    event_id = safe_text(alert.get("id"), 128)
    rule_id = safe_integer(rule.get("id"), 0, 2147483647)
    rule_level = safe_integer(rule.get("level"), 0, 16)

    if not event_id or rule_id is None or rule_level is None:
        return None

    try:
        event_timestamp = parse_timestamp(alert.get("timestamp"))
    except (ValueError, TypeError):
        return None

    groups = rule.get("groups", [])
    if not isinstance(groups, list):
        groups = []

    groups = [
        item[:256]
        for item in groups
        if isinstance(item, str)
    ]

    mitre_source = rule.get("mitre", {})
    mitre = {}

    if isinstance(mitre_source, dict):
        for key in ("id", "tactic", "technique"):
            value = mitre_source.get(key)
            if isinstance(value, (str, int, list)):
                mitre[key] = value

    srcip = None
    srcport = None

    if isinstance(data, dict):
        srcip = safe_ip(data.get("srcip"))
        srcport = safe_integer(data.get("srcport"), 0, 65535)

    return {
        "event_id": event_id,
        "event_timestamp": event_timestamp,
        "rule_id": rule_id,
        "rule_level": rule_level,
        "rule_description": safe_text(rule.get("description")),
        "agent_id": safe_text(agent.get("id"), 128),
        "agent_name": safe_text(agent.get("name"), 256),
        "manager_name": safe_text(manager.get("name"), 256),
        "decoder_name": safe_text(decoder.get("name"), 256),
        "rule_groups": groups,
        "srcip": srcip,
        "srcport": srcport,
        "mitre": Jsonb(mitre),
    }


def save_state(inode, offset):
    STATE_FILE.parent.mkdir(parents=True, exist_ok=True)

    fd, temporary = tempfile.mkstemp(
        prefix=".state-",
        dir=str(STATE_FILE.parent),
    )

    try:
        os.fchmod(fd, 0o600)

        with os.fdopen(fd, "w", encoding="utf-8") as output:
            json.dump(
                {"inode": inode, "offset": offset},
                output,
            )
            output.flush()
            os.fsync(output.fileno())

        os.replace(temporary, STATE_FILE)

        directory_fd = os.open(STATE_FILE.parent, os.O_DIRECTORY)
        try:
            os.fsync(directory_fd)
        finally:
            os.close(directory_fd)

    except Exception:
        try:
            os.unlink(temporary)
        except FileNotFoundError:
            pass
        raise


def load_state():
    try:
        with STATE_FILE.open("r", encoding="utf-8") as source:
            state = json.load(source)

        inode = int(state["inode"])
        offset = int(state["offset"])

        if inode <= 0 or offset < 0:
            raise ValueError("invalid state")

        return inode, offset

    except FileNotFoundError:
        return None

    except Exception as error:
        raise RuntimeError("collector state is invalid") from error


def find_inode_file(inode):
    for entry in os.scandir(ALERT_DIR):
        try:
            if entry.is_file(follow_symlinks=False):
                if entry.inode() == inode:
                    return Path(entry.path)
        except OSError:
            continue

    return None


def open_initial_file(state):
    current_stat = ALERT_FILE.stat()

    if state is None:
        handle = ALERT_FILE.open("rb")
        handle.seek(0, os.SEEK_END)
        offset = handle.tell()

        save_state(current_stat.st_ino, offset)

        logging.info("Initial start at current end of alerts.json")
        return handle, current_stat.st_ino

    old_inode, old_offset = state
    old_path = find_inode_file(old_inode)

    if old_path is not None:
        handle = old_path.open("rb")
        handle.seek(min(old_offset, os.fstat(handle.fileno()).st_size))
        logging.info("Resuming previous alert file")
        return handle, old_inode

    handle = ALERT_FILE.open("rb")

    if current_stat.st_ino == old_inode:
        handle.seek(min(old_offset, current_stat.st_size))
    else:
        handle.seek(0)
        logging.warning(
            "Previous rotated file not found; replaying current file"
        )

    return handle, current_stat.st_ino


def process_line(connection, line):
    try:
        alert = json.loads(line)
    except (json.JSONDecodeError, UnicodeDecodeError):
        logging.warning("Invalid JSON alert line skipped")
        return

    event = extract_event(alert)

    if event is None:
        logging.warning("Alert rejected by field validation")
        return

    with connection.transaction():
        connection.execute(INSERT_SQL, event)


def run():
    logging.info("Wazuh alert collector starting")

    state = load_state()
    handle, active_inode = open_initial_file(state)

    connection = None

    try:
        while True:
            if connection is None or connection.closed:
                try:
                    connection = psycopg.connect(**DB_CONFIG)
                    logging.info("PostgreSQL connection established")
                except Exception as error:
                    logging.error(
                        "PostgreSQL connection failed: %s",
                        type(error).__name__,
                    )
                    time.sleep(5)
                    continue

            line_start = handle.tell()
            line = handle.readline()

            if line:
                if not line.endswith(b"\n"):
                    handle.seek(line_start)
                    time.sleep(POLL_INTERVAL)
                    continue

                try:
                    process_line(connection, line)
                    save_state(active_inode, handle.tell())
                except Exception as error:
                    handle.seek(line_start)
                    logging.error(
                        "Alert processing failed: %s",
                        type(error).__name__,
                    )

                    try:
                        connection.close()
                    except Exception:
                        pass

                    connection = None
                    time.sleep(5)

                continue

            # At EOF: check whether Wazuh rotated alerts.json.
            try:
                current_stat = ALERT_FILE.stat()
            except FileNotFoundError:
                time.sleep(POLL_INTERVAL)
                continue

            if current_stat.st_ino != active_inode:
                handle.close()
                handle = ALERT_FILE.open("rb")
                active_inode = current_stat.st_ino

                save_state(active_inode, 0)
                logging.info("Switched to new alerts.json inode")

            time.sleep(POLL_INTERVAL)

    finally:
        handle.close()

        if connection is not None:
            connection.close()


if __name__ == "__main__":
    run()
PY

chown root:root /usr/local/lib/wazuh-collector/collector.py
chmod 755 /usr/local/lib/wazuh-collector/collector.py
