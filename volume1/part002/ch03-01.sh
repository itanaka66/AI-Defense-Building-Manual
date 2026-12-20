# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 3: Creating the Filter and Running It as a Service
# Section: 3.2 Creating the Filter
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 3 in this part

pct exec 109 -- bash -c 'cat > /usr/local/sbin/postgresql-wazuh-filter.py <<'"'"'PY'"'"'
#!/usr/bin/env python3

import os
import re
import time

SOURCE = "/var/log/postgresql/postgresql-17-main.log"
OUTPUT = "/var/log/postgresql-wazuh/events.log"

# Parse only the leading part of the standard PostgreSQL log.
PREFIX = re.compile(
    r"^(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}(?:\.\d+)?(?: [A-Z]{2,5})?)"
    r" \[\d+\] (?:\S+ )?"
    r"(PANIC|FATAL|ERROR|WARNING):"
)

AUTH_FAILURE = re.compile(
    r"\bpassword authentication failed\b",
    re.IGNORECASE
)

EVENTS = {
    "PANIC": "POSTGRESQL_PANIC",
    "FATAL": "POSTGRESQL_FATAL",
    "ERROR": "POSTGRESQL_ERROR",
    "WARNING": "POSTGRESQL_WARNING",
}

def classify(line):
    match = PREFIX.match(line)
    if not match:
        return None

    timestamp, severity = match.groups()

    if severity == "FATAL" and AUTH_FAILURE.search(line):
        event = "POSTGRESQL_AUTH_FAILURE"
    else:
        event = EVENTS[severity]

    # Do not output the original log message, SQL, user names, etc.
    return f"{timestamp} {event}\n"


def main():
    os.umask(0o027)

    with open(SOURCE, "r", encoding="utf-8", errors="replace") as source:
        # Do not forward past logs written before startup.
        source.seek(0, os.SEEK_END)

        with open(OUTPUT, "a", encoding="utf-8") as output:
            current_inode = os.stat(SOURCE).st_ino

            while True:
                line = source.readline()

                if line:
                    event = classify(line)
                    if event:
                        output.write(event)
                        output.flush()
                    continue

                time.sleep(1)

                try:
                    info = os.stat(SOURCE)
                except FileNotFoundError:
                    continue

                # Follow log file replacement and rotation.
                if info.st_ino != current_inode:
                    source.close()
                    source = open(
                        SOURCE, "r",
                        encoding="utf-8",
                        errors="replace"
                    )
                    source.seek(0, os.SEEK_END)
                    current_inode = info.st_ino

                # Follow truncation by copytruncate.
                elif info.st_size < source.tell():
                    source.seek(0)


if __name__ == "__main__":
    main()
PY

chmod 0750 /usr/local/sbin/postgresql-wazuh-filter.py
chown root:root /usr/local/sbin/postgresql-wazuh-filter.py

echo "===== SCRIPT PERMISSIONS ====="
stat -c "%U:%G %a %n" /usr/local/sbin/postgresql-wazuh-filter.py

echo "===== PYTHON SYNTAX CHECK ====="
python3 -m py_compile /usr/local/sbin/postgresql-wazuh-filter.py
echo "Python syntax OK"
'
