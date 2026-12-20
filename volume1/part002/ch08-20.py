#!/usr/bin/env python3
# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 20 of chapter 8 in this part


import ipaddress
import json
import os
import re
import time

SOURCE = "/var/log/postgresql/postgresql-17-main.log"
OUTPUT = "/var/log/postgresql-wazuh/events.log"

PREFIX = re.compile(
    r"^(?P<timestamp>\d{4}-\d{2}-\d{2} "
    r"\d{2}:\d{2}:\d{2}(?:\.\d+)?(?: [A-Z]{2,5})?)"
    r" \[(?P<pid>\d+)\]\s+"
    r"(?:\S+ )?"
    r"(?P<severity>PANIC|FATAL|ERROR|WARNING|LOG):"
)

HOST = re.compile(
    r"\bhost=(?:\"([^\"]+)\"|([^\s,]+))",
    re.IGNORECASE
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

IP_TTL = 300
MAX_CONNECTIONS = 10000

connections = {}


def extract_ip(line):
    match = HOST.search(line)
    if not match:
        return None

    value = (match.group(1) or match.group(2) or "").strip()
    value = value.strip("[]")

    if "%" in value:
        value = value.split("%", 1)[0]

    try:
        return str(ipaddress.ip_address(value))
    except ValueError:
        return None


def classify(line, now=None):
    if now is None:
        now = time.monotonic()

    match = PREFIX.match(line)
    if not match:
        return None

    timestamp = match.group("timestamp")
    pid = match.group("pid")
    severity = match.group("severity")

    expired = [
        key for key, (_, created) in connections.items()
        if now - created > IP_TTL
    ]
    for key in expired:
        connections.pop(key, None)

    if severity == "LOG" and "connection received:" in line.lower():
        ip = extract_ip(line)

        connections.pop(pid, None)

        if ip:
            connections[pid] = (ip, now)

            while len(connections) > MAX_CONNECTIONS:
                oldest = next(iter(connections))
                connections.pop(oldest, None)

        return None

    if severity == "LOG" and "disconnection:" in line.lower():
        connections.pop(pid, None)
        return None

    if severity == "FATAL" and AUTH_FAILURE.search(line):
        event = {
            "timestamp": timestamp,
            "event": "POSTGRESQL_AUTH_FAILURE",
        }

        connection = connections.pop(pid, None)
        if connection:
            event["srcip"] = connection[0]

        return json.dumps(event, ensure_ascii=True) + "\n"

    if severity in EVENTS:
        event = {
            "timestamp": timestamp,
            "event": EVENTS[severity],
        }
        return json.dumps(event, ensure_ascii=True) + "\n"

    return None


def main():
    os.umask(0o027)

    with open(SOURCE, "r", encoding="utf-8", errors="replace") as source:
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

                if info.st_ino != current_inode:
                    source.close()
                    source = open(
                        SOURCE, "r",
                        encoding="utf-8",
                        errors="replace"
                    )
                    source.seek(0, os.SEEK_END)
                    current_inode = info.st_ino

                elif info.st_size < source.tell():
                    source.seek(0)


if __name__ == "__main__":
    main()
