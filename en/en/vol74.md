---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 74: Restarting the Stopped Wazuh Manager"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 74 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". At the end of Part 73, the events fetched from VM 230 through the Relay numbered 0 for the last 24 hours. Here we investigate and fix the cause.

1. Query the Indexer directly and confirm that the events are missing on the Indexer side, not in the Relay
2. Find that the Wazuh Manager has stopped in the `failed` state (failed to start)
3. Pin down that the failure is in starting the Wazuh API (`wazuh-apid`), and check the logs, settings, dependency packages and OOM in turn
4. Find PID files left behind with no actual process, and PID files pointing to PIDs reused by another process (the Indexer), and delete only those PID files
5. Try running the API on its own, then start the Wazuh Manager once
6. Confirm that alerts are created again and reach VM 230

Event bodies, IP addresses and credentials are not displayed.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 220**: security-core (root. When logged in as `ag`, become root with `sudo -i`)
  - **VM 230**: ai-defense-manager

> **Caution:** Many of the investigation steps in this part read `/var/ossec/bin/wazuh-control` and `/var/ossec/var/run`, so run them as root. As `ag`, they stop partway for lack of permission. Also, pasting a long check all at once sometimes mixed up the input in the terminal. In that case, split the checks into smaller pieces.

# Chapter 1: Isolating Why There Are 0 Events

## 1.1 How the Indexer Search Works

> **Run on: VM 220**

```bash
set -euo pipefail
cd /opt/ai-defense-relay

echo "===== 1. RELAY INDEXER QUERY IMPLEMENTATION ====="
sed -n '220,280p' relay.py

echo
echo "===== 2. RELAY ALERT RESPONSE SHAPE ====="
sed -n '180,225p' relay.py

echo
echo "===== 3. INDEXER CONNECTION SETTINGS (NAMES ONLY) ====="
grep -nE 'INDEXER_URL|INDEXER_HOST|INDEXER_PORT|INDEXER_INDEX|INDEXER_AUTH|INDEXER_TLS|requests\.|urllib3|httpx|opensearch' relay.py \
  | sed -E 's/(INDEXER_AUTH|INDEXER_PASSWORD|API_TOKEN)/[SECRET_VARIABLE]/g'

echo
echo "===== SOURCE INSPECTION COMPLETE ====="
```

The Relay searches `https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search` inside VM 220 for events whose `timestamp` is within the specified time.

> **Run on: VM 220**

```bash
set -euo pipefail
cd /opt/ai-defense-relay

echo "===== 1. CREDENTIAL FILE NAMES (NOT CONTENTS) ====="
python3 - <<'PY'
import ast
from pathlib import Path

tree = ast.parse(Path("relay.py").read_text())
for node in ast.walk(tree):
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
        if node.func.id == "credential" and node.args:
            arg = node.args[0]
            if isinstance(arg, ast.Constant) and isinstance(arg.value, str):
                print(f"CREDENTIAL_NAME={arg.value}")
            else:
                print("CREDENTIAL_NAME=<dynamic>")
PY

echo
echo "===== 2. INDEXER QUERY BUILDER ====="
sed -n '195,245p' relay.py

echo
echo "===== 3. INDEXER CREDENTIAL DIRECTORY METADATA ====="
PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
CRED_DIR="$(tr '\0' '\n' < "/proc/$PID/environ" | sed -n 's/^CREDENTIALS_DIRECTORY=//p')"
if [ -n "$CRED_DIR" ] && [ -d "$CRED_DIR" ]; then
  find "$CRED_DIR" -maxdepth 1 -type f -printf 'CREDENTIAL_FILE=%f MODE=%m SIZE=%s\n' | sort
else
  echo "CREDENTIAL_DIRECTORY_UNAVAILABLE"
fi

echo
echo "===== READ-ONLY INSPECTION COMPLETE ====="
```

> **Run on: VM 220**

```bash
set -euo pipefail

echo "===== 1. RELAY SYSTEMD UNIT CREDENTIAL MAPPINGS ====="
systemctl cat ai-defense-relay.service |
  sed -E \
    -e 's/(LoadCredentialEncrypted?=)[^: ]+:[^ ]+/\1[CREDENTIAL_MAPPING_REDACTED]/g' \
    -e 's/(Environment=).*$/\1[REDACTED]/'

echo
echo "===== 2. SYSTEMD CREDENTIAL SOURCE METADATA ====="
systemctl show ai-defense-relay.service \
  -p FragmentPath -p DropInPaths -p User -p Group \
  -p LoadCredential -p LoadCredentialEncrypted --no-pager |
  sed -E 's/(LoadCredentialEncrypted?=).*/\1[REDACTED]/'

echo
echo "===== 3. CREDENTIAL SOURCE FILE EXISTENCE ====="
for f in /etc/credstore /etc/credstore.encrypted; do
  if [ -d "$f" ]; then
    find "$f" -maxdepth 1 -type f \
      \( -name '*relay*' -o -name '*indexer*' \) \
      -printf '%p OWNER=%u:%g MODE=%m SIZE=%s\n'
  fi
done

echo
echo "===== CREDENTIAL MAPPING INSPECTION COMPLETE ====="
```

The Relay connects to the Indexer using the read-only account `ai-defense-reader` and a dedicated CA certificate.

## 1.2 Querying the Indexer Directly

Using the same credentials and TLS verification as the Relay, we search the Indexer from a temporary systemd unit. No settings or files are changed; only the search API is used.

> **Run on: VM 220**

```bash
set -euo pipefail

echo "===== INDEXER DIRECT READ-ONLY QUERY: LAST 24 HOURS ====="

systemd-run --quiet --wait --pipe --collect \
  --property=User=ai-defense-relay \
  --property=Group=ai-defense-relay \
  --property=LoadCredential=relay-token:/etc/credstore/ai-defense-relay-token \
  --property=LoadCredential=indexer-password:/etc/credstore/ai-defense-indexer-password \
  --property=LoadCredential=indexer-ca:/etc/credstore/ai-defense-indexer-ca \
  /usr/bin/python3 -c '
import os, json, ssl, base64, urllib.request, urllib.error
from pathlib import Path

d = Path(os.environ["CREDENTIALS_DIRECTORY"])
password = (d / "indexer-password").read_text().strip()
auth = "Basic " + base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()

query = {
    "size": 100,
    "track_total_hits": True,
    "sort": [{"timestamp": {"order": "desc"}}],
    "_source": [
        "timestamp", "rule.id", "rule.level", "rule.description",
        "rule.groups", "decoder.name", "agent.id", "agent.name",
        "data.srcip", "data.dstip"
    ],
    "query": {"range": {"timestamp": {"gte": "now-1440m"}}}
}

req = urllib.request.Request(
    "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search",
    data=json.dumps(query).encode(),
    headers={
        "Authorization": auth,
        "Content-Type": "application/json",
        "Accept": "application/json"
    },
    method="POST"
)

try:
    ctx = ssl.create_default_context(cafile=str(d / "indexer-ca"))
    with urllib.request.urlopen(req, context=ctx, timeout=15) as r:
        payload = json.loads(r.read())
        hits = payload.get("hits", {}).get("hits", [])
        total = payload.get("hits", {}).get("total", 0)
        if isinstance(total, dict):
            total = total.get("value", 0)

    def has_path(source, path):
        value = source
        for key in path.split("."):
            if not isinstance(value, dict) or key not in value:
                return False
            value = value[key]
        return value is not None and value != ""

    sources = [
        h.get("_source", {}) for h in hits
        if isinstance(h, dict) and isinstance(h.get("_source"), dict)
    ]

    print("INDEXER_HTTP=200")
    print(f"TOTAL_MATCHES={total}")
    print(f"RETURNED_HITS={len(sources)}")
    for field in ("agent.name", "data.srcip", "data.dstip"):
        count = sum(has_path(s, field) for s in sources)
        print(f"{field.replace(chr(46), chr(95)).upper()}_PRESENT={count}")

except urllib.error.HTTPError as e:
    print(f"INDEXER_HTTP={e.code}")
    print("INDEXER_QUERY=FAILED")
except Exception as e:
    print("INDEXER_QUERY=FAILED")
    print(f"ERROR_TYPE={type(e).__name__}")
'

echo
echo "===== DIRECT INDEXER QUERY COMPLETE ====="
```

| Item checked | Result |
|---|---|
| HTTPS and authentication to the Indexer | succeeded (HTTP 200) |
| Search result for the last 24 hours | 0 |

The direct cause was not the Relay's conversion but **that there were no events in what the Indexer searches**.

## 1.3 The Wazuh Manager Has Stopped

> **Run on: VM 220**

```bash
set -euo pipefail

echo "===== 1. WAZUH MANAGER SERVICE STATUS ====="
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== 2. INDEXER SERVICE STATUS ====="
systemctl show wazuh-indexer.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== 3. WAZUH LOG FILE METADATA ====="
for f in \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/alerts.log \
  /var/ossec/logs/ossec.log
do
  if [ -e "$f" ]; then
    stat -c 'FILE=%n SIZE=%s MODIFIED=%y OWNER=%U:%G' "$f"
  else
    echo "MISSING=$f"
  fi
done

echo
echo "===== 4. INDEXER OUTPUT CONFIGURATION LOCATIONS ====="
grep -nE 'indexer|<indexer>|<enabled>|<hosts>|<ssl>|<json>' \
  /var/ossec/etc/ossec.conf \
  | sed -E 's/(password|username|certificate|key)([^<]*<)[^<]*(<\/)/\1\2[REDACTED]\3/Ig' \
  | head -80

echo
echo "===== SERVICE AND LOG METADATA CHECK COMPLETE ====="
```

**The Wazuh Manager was in the `failed` state.** The Indexer is `active (running)`. The last updates of `alerts.json` and `alerts.log` were at 20:41 UTC on November 24, and no alerts had been created since then.

> **Run on: VM 220**

```bash
set -euo pipefail

echo "===== 1. WAZUH MANAGER FAILURE DETAILS ====="
systemctl show wazuh-manager.service \
  -p Result -p ExecMainCode -p ExecMainStatus \
  -p ActiveState -p SubState -p InactiveEnterTimestamp \
  -p ExecMainStartTimestamp -p NRestarts --no-pager

echo
echo "===== 2. SYSTEMD STATUS ====="
systemctl status wazuh-manager.service --no-pager -l || true

echo
echo "===== 3. MANAGER JOURNAL: RECENT 100 LINES ====="
journalctl -u wazuh-manager.service -n 100 --no-pager \
  -o short-iso |
  sed -E \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g' \
    -e 's/(password|token|secret)([=: ]+)[^ ]+/\1\2[REDACTED]/Ig'

echo
echo "===== 4. WAZUH LOG ERROR SUMMARY ====="
if [ -r /var/ossec/logs/ossec.log ]; then
  grep -Ei 'error|critical|fatal|failed|invalid|cannot|unable' \
    /var/ossec/logs/ossec.log | tail -60 |
    sed -E \
      -e 's/(password|token|secret)([=: ]+)[^ ]+/\1\2[REDACTED]/Ig' \
      -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g' || true
fi

echo
echo "===== FAILURE DIAGNOSTIC COMPLETE ====="
```

In the start on November 24, the Manager's other components proceeded with startup, but at the end `wazuh-apid did not start correctly` appeared and the start of the Manager as a whole failed. The same failure happened more than once.

# Chapter 2: Investigating the Wazuh API Start Failure

## 2.1 The API Logs and Processes

> **Run on: VM 220**

```bash
set -euo pipefail

echo "===== 1. WAZUH API LOG FILES ====="
find /var/ossec/logs -maxdepth 2 -type f \
  \( -iname '*api*' -o -iname '*wazuh*' \) \
  -printf '%p SIZE=%s MODIFIED=%TY-%Tm-%TdT%TH:%TM:%TS\n' |
  sort

echo
echo "===== 2. WAZUH API PROCESS STATUS ====="
pgrep -a -f 'wazuh-apid|wazuh-authd' || true

echo
echo "===== 3. API PORT STATUS ====="
ss -ltnp | grep -E '(:55000[[:space:]]|State)' || true

echo
echo "===== 4. API LOG RECENT ERRORS ====="
for f in /var/ossec/logs/api.log /var/ossec/logs/api.json; do
  if [ -r "$f" ]; then
    echo "--- $f ---"
    tail -n 80 "$f" |
      strings |
      grep -Ei 'error|critical|fatal|failed|exception|traceback|address already in use|permission denied' |
      tail -n 40 || true
  fi
done

echo
echo "===== 5. API CONFIG FILE METADATA ====="
for f in /var/ossec/api/configuration/api.yaml \
         /var/ossec/api/configuration/api.yaml.default; do
  if [ -e "$f" ]; then
    stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s MODIFIED=%y' "$f"
  fi
done

echo
echo "===== API DIAGNOSTIC COMPLETE ====="
```

There was no `wazuh-apid` process, and nothing was listening on the API port `55000`. Without installing `strings`, we read the logs with the standard `grep -a`.

> **Run on: VM 220**

```bash
set -euo pipefail

echo "===== 1. API LOG: ERROR AND STARTUP MESSAGES ====="
grep -aEin \
  'error|critical|fatal|failed|exception|traceback|address already in use|permission denied|started|starting|uvicorn|bind|listen' \
  /var/ossec/logs/api.log |
  tail -n 100 |
  sed -E \
    -e 's/(password|token|secret)([=: ]+)[^ ,"]+/\1\2[REDACTED]/Ig' \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g' || true

echo
echo "===== 2. API LOG LAST LINES ====="
tail -n 50 /var/ossec/logs/api.log |
  sed -E \
    -e 's/(password|token|secret)([=: ]+)[^ ,"]+/\1\2[REDACTED]/Ig' \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g'

echo
echo "===== 3. API SERVICE / PROCESS STATE ====="
systemctl status wazuh-manager.service --no-pager -l || true
pgrep -a -f 'wazuh-apid|uvicorn|fastapi' || true

echo
echo "===== API LOG INSPECTION COMPLETE ====="
```

The API was handling requests until 20:57:34 UTC on November 24. In the Manager start at 21:01:08 UTC, `wazuh-apid: Process 1587 not used by Wazuh, removing...` appeared, after which PID 1587 is recorded as `Killed`. There were no logs indicating a mistake in the API settings or a port conflict.

## 2.2 PID Files and OOM

> **Run on: VM 220**

```bash
set -euo pipefail

echo "===== 1. WAZUH API PID FILES ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -iname '*api*' \
  -exec stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s MODIFIED=%y' {} \;

echo
echo "===== 2. API PID FILE CONTENTS (NUMERIC ONLY) ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -iname '*api*' -print0 |
while IFS= read -r -d '' f; do
  printf 'FILE=%s ' "$f"
  if [[ "$(cat "$f" 2>/dev/null)" =~ ^[0-9]+$ ]]; then
    printf 'PID=%s\n' "$(cat "$f")"
  else
    echo "CONTENT=NON_NUMERIC_OR_EMPTY"
  fi
done

echo
echo "===== 3. RELATED PROCESS STATUS ====="
ps -eo pid,ppid,user,stat,lstart,comm,args |
  grep -E '[w]azuh-apid|[w]azuh-control|[u]vicorn' || true

echo
echo "===== 4. MANAGER LOG API REFERENCES ====="
grep -aEin 'wazuh-apid|api.*(error|fail|exception)|pid.*api' \
  /var/ossec/logs/ossec.log |
  tail -n 60 || true

echo
echo "===== 5. KERNEL OOM / PROCESS KILL RECORDS ====="
journalctl -k --since '2026-11-24 20:45:00 UTC' \
  --until '2026-11-24 21:10:00 UTC' --no-pager |
  grep -Ei 'oom|out of memory|killed process|segfault|wazuh' |
  tail -n 40 || true

echo
echo "===== PID DIAGNOSTIC COMPLETE ====="
```

The PID files for the API's child processes remained from an old start at 07:18 on November 24. There was no OOM record (forced termination due to lack of memory) in the kernel log.

## 2.3 The API Settings and Dependency Packages

`-t` for `wazuh-apid` only reads and checks the configuration file without becoming a daemon.

> **Run on: VM 220**

```bash
echo "===== WAZUH API CONFIGURATION TEST ====="
sudo /var/ossec/bin/wazuh-apid -t
RC=$?
echo "API_CONFIG_TEST_EXIT=$RC"
echo "===== TEST COMPLETE ====="
```

The exit code of `wazuh-apid -t` was `0`.

> **Run on: VM 220**

```bash
set -u

echo "===== 1. WAZUH API VERSION ====="
/var/ossec/bin/wazuh-apid -V

echo
echo "===== 2. PYTHON DEPENDENCY IMPORT CHECK ====="
/var/ossec/framework/python/bin/python3 - <<'PY'
import importlib
import importlib.metadata

packages = [
    ("uvicorn", "uvicorn"),
    ("connexion", "connexion"),
    ("uvloop", "uvloop"),
    ("PyJWT", "jwt"),
    ("psutil", "psutil"),
    ("content-size-limit-asgi", "content_size_limit_asgi"),
]

for distribution, module in packages:
    try:
        importlib.import_module(module)
        try:
            version = importlib.metadata.version(distribution)
        except importlib.metadata.PackageNotFoundError:
            version = "version metadata unavailable"
        print(f"{distribution}: IMPORT_OK ({version})")
    except Exception as exc:
        print(f"{distribution}: IMPORT_FAILED ({type(exc).__name__}: {exc})")
PY

echo
echo "===== 3. API PATH PERMISSIONS ====="
namei -l /var/ossec/api/scripts/wazuh_apid.py
namei -l /var/ossec/logs/api.log
namei -l /var/ossec/var/run

echo
echo "===== 4. API FILE METADATA ====="
stat -c '%n | %F | %U:%G | %a | %s bytes | %y' \
  /var/ossec/api/scripts/wazuh_apid.py \
  /var/ossec/logs/api.log \
  /var/ossec/var/run

echo
echo "===== INSPECTION COMPLETE ====="
```

| Item checked | Result |
|---|---|
| Wazuh API | 4.14.10 |
| `api.yaml` | still the template (all comments); runs with the default settings |
| Configuration check (`-t`) | exit code `0` |
| The API's main Python dependency packages | all imported successfully |
| Permissions of the API scripts, logs and runtime directory | no obvious problem |
| systemd start timeout and memory limit | the failure was a few seconds after start (not the 45-second timeout); `MemoryMax` is unlimited |

It became unlikely that a mistake in the configuration file or a missing dependency package was the main cause.

# Chapter 3: Finding and Deleting the Leftover PID Files

## 3.1 Matching PID Files Against Processes

> **Run on: VM 220**

```bash
set -u

echo "===== 1. ADDITIONAL DAEMON LIST ====="
if [ -r /var/ossec/bin/.process_list ]; then
  grep -nE 'CDAEMONS|DAEMONS|wazuh-' /var/ossec/bin/.process_list |
    sed -E 's/(TOKEN|PASSWORD|SECRET|KEY)[^=]*=.*/\1=[REDACTED]/I' |
    head -n 100
else
  echo "PROCESS_LIST_NOT_FOUND"
fi

echo
echo "===== 2. PID FILE TO PROCESS MATCH ====="
for f in /var/ossec/var/run/wazuh-*.pid; do
  [ -f "$f" ] || continue
  name=$(basename "$f")
  pid=$(cat "$f" 2>/dev/null || true)

  if [[ "$pid" =~ ^[0-9]+$ ]]; then
    if [ -d "/proc/$pid" ]; then
      comm=$(cat "/proc/$pid/comm" 2>/dev/null || echo UNKNOWN)
      state=$(awk '/^State:/ {print $2}' "/proc/$pid/status" 2>/dev/null || echo UNKNOWN)
      cmd=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null |
        cut -c1-180)
      printf '%s | PID=%s | EXISTS | COMM=%s | STATE=%s | CMD=%s\n' \
        "$name" "$pid" "$comm" "$state" "$cmd"
    else
      printf '%s | PID=%s | PROCESS_ABSENT\n' "$name" "$pid"
    fi
  else
    printf '%s | EMPTY_OR_INVALID_PID_FILE\n' "$name"
  fi
done

echo
echo "===== 3. API CHILD PROCESS FILES ====="
for f in /var/ossec/var/run/wazuh-apid*.pid; do
  [ -f "$f" ] || continue
  stat -c '%n | size=%s | owner=%U:%G | mode=%a' "$f"
done

echo
echo "===== 4. PID FILE INSPECTION COMPLETE ====="
```

**Wazuh PID files pointed to PIDs reused by other processes that are running now.**

- `wazuh-authd-1633.pid` → now the Wazuh Indexer's Java process
- `wazuh-db-1649.pid` → now also the Wazuh Indexer's Java process

For the four API child processes and the PIDs of some Wazuh daemons, the processes did not exist.

## 3.2 How Startup Is Judged

> **Run on: VM 220**

```bash
echo "===== WAZUH PSTATUS IMPLEMENTATION ====="
sed -n '455,510p' /var/ossec/bin/wazuh-control
```

> **Run on: VM 220**

```bash
echo "===== WAZUH CHECKPID IMPLEMENTATION ====="
grep -n -A55 -B8 'checkpid()' /var/ossec/bin/wazuh-control

echo
echo "===== WAZUH DAEMON LIST DEFINITIONS ====="
grep -n -E '^(DAEMONS|SDAEMONS|CDAEMONS|OP_SDAEMONS|MAX_ITERATION)=' \
  /var/ossec/bin/wazuh-control
```

`pstatus()` in `wazuh-control` only checks whether the PID in a PID file exists (`ps -p` and `kill -0`); it does not check whether that process is really a Wazuh daemon. If the Indexer's PID is mistaken for `wazuh-authd` or `wazuh-db`, those daemons may be wrongly judged to be already running.

Also, `checkpid()` reads the target daemons only when `/var/ossec/bin/.process_list` exists. This environment has no `.process_list`, so `checkpid()` effectively does nothing. Leftover PID files are not cleaned up automatically.

## 3.3 Checking Again

> **Run on: VM 220**

```bash
echo "===== STALE PID REVALIDATION ====="

for f in \
  /var/ossec/var/run/wazuh-apid_auth-1588.pid \
  /var/ossec/var/run/wazuh-apid_auth-1589.pid \
  /var/ossec/var/run/wazuh-apid_events-1595.pid \
  /var/ossec/var/run/wazuh-apid_exec-1592.pid \
  /var/ossec/var/run/wazuh-authd-1633.pid \
  /var/ossec/var/run/wazuh-db-1649.pid \
  /var/ossec/var/run/wazuh-db-1665.pid
do
  [ -f "$f" ] || continue

  pid=$(cat "$f" 2>/dev/null)

  if ! [[ "$pid" =~ ^[0-9]+$ ]]; then
    echo "$(basename "$f"): EMPTY_OR_INVALID"
  elif [ -d "/proc/$pid" ]; then
    echo "$(basename "$f"): PID_EXISTS"
    ps -p "$pid" -o pid=,ppid=,stat=,comm=
  else
    echo "$(basename "$f"): PROCESS_ABSENT"
  fi
done

echo "===== REVALIDATION COMPLETE ====="
```

| File | Check result | Action |
|---|---|---|
| `wazuh-apid_auth-1588.pid` | no process | delete |
| `wazuh-apid_auth-1589.pid` | no process | delete |
| `wazuh-apid_events-1595.pid` | no process | delete |
| `wazuh-apid_exec-1592.pid` | no process | delete |
| `wazuh-authd-1633.pid` | PID overlaps the Indexer's Java | delete only the PID file |
| `wazuh-db-1649.pid` | PID overlaps the Indexer's Java | delete only the PID file |
| `wazuh-db-1665.pid` | empty file | delete |

## 3.4 Deleting the Seven PID Files

We delete only the PID files and send no `kill` to any process. The Indexer's Java process is not stopped either. No service operations are performed.

> **Run on: VM 220**

```bash
set -eu

DIR=/var/ossec/var/run

FILES="
wazuh-apid_auth-1588.pid
wazuh-apid_auth-1589.pid
wazuh-apid_events-1595.pid
wazuh-apid_exec-1592.pid
wazuh-authd-1633.pid
wazuh-db-1649.pid
wazuh-db-1665.pid
"

echo "===== 1. PRE-DELETE VALIDATION ====="
for name in $FILES; do
    f="$DIR/$name"
    if [ ! -f "$f" ]; then
        echo "ABORT: expected file missing: $name"
        exit 1
    fi
done

echo "ALL_7_TARGETS_PRESENT"

echo
echo "===== 2. DELETE APPROVED PID FILES ONLY ====="
for name in $FILES; do
    rm -- "$DIR/$name"
    echo "DELETED: $name"
done

echo
echo "===== 3. VERIFY DELETION ====="
for name in $FILES; do
    if [ -e "$DIR/$name" ]; then
        echo "ERROR: STILL_EXISTS: $name"
        exit 1
    else
        echo "ABSENT: $name"
    fi
done

echo
echo "===== 4. VERIFY INDEXER PROCESS STILL EXISTS ====="
for pid in 1633 1649; do
    if [ -d "/proc/$pid" ]; then
        ps -p "$pid" -o pid=,stat=,comm=
    else
        echo "WARNING: PID $pid no longer exists"
    fi
done

echo
echo "===== CLEANUP COMPLETE ====="
```

We confirmed that the seven files were gone and the Indexer process remained.

# Chapter 4: Restarting the Wazuh Manager

## 4.1 Trying the API on Its Own

Without starting the whole Manager, we run only the API in the foreground for up to 30 seconds and look directly at any error just before it ends. In this test, the RBAC database is checked (with permission adjustments or migration if needed), port `55000` is listened on temporarily, and the API's child processes and PID files are created temporarily.

> **Run on: VM 220**

```bash
echo "===== 1. PRECHECK: API PROCESS ====="
if pgrep -x wazuh-apid >/dev/null 2>&1; then
    echo "ABORT: wazuh-apid process already exists"
    pgrep -a -x wazuh-apid
    exit 0
fi

echo
echo "===== 2. PRECHECK: API PORT 55000 ====="
if ss -lntp 2>/dev/null | grep -q ':55000[[:space:]]'; then
    echo "ABORT: port 55000 is already occupied"
    ss -lntp 2>/dev/null | grep ':55000[[:space:]]'
    exit 0
fi

echo "PRECHECK=PASS"

echo
echo "===== 3. FOREGROUND API DIAGNOSTIC (MAX 30 SECONDS) ====="
timeout --signal=TERM --kill-after=5s 30s \
    /var/ossec/bin/wazuh-apid -f 2>&1
RC=$?
echo "API_DIAGNOSTIC_EXIT=$RC"

echo
echo "===== 4. POSTCHECK: API PROCESS ====="
pgrep -a -x wazuh-apid || echo "NO wazuh-apid PROCESS"

echo
echo "===== 5. POSTCHECK: API PORT ====="
ss -lntp 2>/dev/null | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 6. API PID FILE METADATA ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-apid*.pid' \
  -printf '%f owner=%u:%g mode=%m size=%s modified=%TY-%Tm-%TdT%TH:%TM:%TS\n' \
  2>/dev/null

echo
echo "===== DIAGNOSTIC COMPLETE ====="
```

**The Wazuh API started correctly on its own.** The RBAC database check and the API initialization succeeded, it listened on `0.0.0.0:55000` and `[::]:55000`, and it returned `401` (as expected) to an unauthenticated request to `/`. After the 30-second limit, `Shutdown wazuh-apid server.` appeared.

> **Run on: VM 220**

```bash
echo "===== 1. DIAGNOSTIC PROCESS STATUS ====="
ps -p 221957,221959,221960,221963,221966 \
  -o pid,ppid,user,stat,comm 2>/dev/null || true

echo
echo "===== 2. API PORT STATUS ====="
ss -lntp | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 3. API PID FILE METADATA ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-apid*.pid' \
  -printf '%f owner=%u:%g mode=%m size=%s\n' |
sort

echo
echo "===== 4. WAZUH MANAGER STATUS ====="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "===== CHECK COMPLETE ====="
```

We confirmed that the API's main and worker processes started in the test did not remain and that nothing was listening on port `55000`. The Manager is still `failed`.

## 4.2 Starting the Manager Once

No settings are changed and no PID files are deleted by hand. `ai-defense-manager.service` is not touched.

> **Run on: VM 220**

```bash
echo "===== 1. START WAZUH MANAGER (ONE TIME) ====="
START_TIME=$(date --iso-8601=seconds)
systemctl start wazuh-manager
START_RC=$?
echo "SYSTEMCTL_START_EXIT=$START_RC"

echo
echo "===== 2. MANAGER SERVICE STATUS ====="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "===== 3. API PROCESS STATUS ====="
pgrep -a -f 'wazuh-apid|wazuh_apid' || echo "NO API PROCESS FOUND"

echo
echo "===== 4. API PORT STATUS ====="
ss -lntp | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 5. STARTUP JOURNAL ====="
journalctl -u wazuh-manager \
  --since "$START_TIME" \
  --no-pager -o short-iso |
tail -100

echo
echo "===== 6. START RESULT ====="
echo "SYSTEMCTL_START_EXIT=$START_RC"
echo "===== CHECK COMPLETE ====="
```

`systemctl start wazuh-manager` finished normally and the Manager became `active (running)`. The API properly became a daemon and is listening on port `55000`. The start log showed that before starting, the API judged the worker PID files left by the 4.1 test as "no process" and cleaned them up, then `Started wazuh-apid...`, and finally `Completed.`

> **Caution:** For the two start failures on November 24 (06:59 and 21:01 UTC), who forcibly terminated PID 1587 and the other processes could not be identified in the end (see the Missing Information Memo). The fix here was to clean up the leftover PID files and then restart.

## 4.3 Whether Alerts Are Being Created

> **Run on: VM 220**

```bash
echo "===== 1. WAZUH DAEMON STATUS ====="
/var/ossec/bin/wazuh-control status

echo
echo "===== 2. REGISTERED AGENT STATUS ====="
/var/ossec/bin/agent_control -lc

echo
echo "===== 3. ALERT FILE METADATA ====="
stat -c '%n SIZE=%s MODIFIED=%y OWNER=%U:%G MODE=%a' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/alerts.log

echo
echo "===== 4. RECENT ALERT SUMMARY (NO RAW EVENT CONTENT) ====="
if [ -s /var/ossec/logs/alerts/alerts.json ]; then
  tail -100 /var/ossec/logs/alerts/alerts.json |
  jq -s '{
    parsed_events: length,
    latest_timestamp: (map(.timestamp // empty) | last // null),
    severity_counts: (group_by(.rule.level // "unknown") |
      map({level: (.[0].rule.level // "unknown"), count: length})),
    agent_names_present: (map(select(.agent.name? != null)) | length),
    source_ip_present: (map(select(.data.srcip? != null)) | length),
    destination_ip_present: (map(select(.data.dstip? != null)) | length)
  }'
else
  echo "ALERT_FILE_EMPTY_OR_MISSING"
fi

echo
echo "===== CHECK COMPLETE ====="
```

| Item checked | Result |
|---|---|
| Main daemons (`analysisd`, `remoted`, `logcollector`, `modulesd`, `db`, `authd`, `apid` and so on) | running |
| Registered agents (`pve`, `lxc-prometheus`, `lxc-grafana`, `postgresql`) | all 4 `Active` |
| `alerts.json` | updated after the start (checked the latest 100) |
| `agent.name` in the latest 100 | present in all 100 |
| `data.srcip` and `data.dstip` in the latest 100 | 0 (this group of alerts contains no IPs) |

`wazuh-clusterd`, `wazuh-maild` and others being stopped is not a problem, because these daemons are not used in this configuration.

## 4.4 Whether Events Reach VM 230

On VM 230, we call the existing fetch function as the `ai-defense` user. Only a GET to the Relay is made; bodies, IP addresses and credentials are not displayed.

> **Run on: VM 230**

```bash
echo "===== WAZUH RELAY EVENT RETRIEVAL TEST ====="

sudo -u ai-defense env PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
from collections import Counter

from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    try:
        events = await fetch_wazuh_events(limit=100, since_minutes=60)
    except Exception as exc:
        print("RELAY_FETCH=FAILED")
        print("ERROR_TYPE=" + type(exc).__name__)
        return

    print("RELAY_FETCH=SUCCESS")
    print("EVENT_COUNT=" + str(len(events)))
    print("AGENT_NAME_PRESENT=" + str(sum(bool(e.agent_name) for e in events)))
    print("SOURCE_IP_PRESENT=" + str(sum(bool(e.source_ip) for e in events)))
    print("DESTINATION_IP_PRESENT=" + str(sum(bool(e.destination_ip) for e in events)))
    print("SEVERITY_COUNTS=" + str(dict(Counter(e.severity for e in events))))
    timestamps = [e.observed_at.isoformat() for e in events if e.observed_at]
    print("OLDEST_EVENT=" + (min(timestamps) if timestamps else "NONE"))
    print("LATEST_EVENT=" + (max(timestamps) if timestamps else "NONE"))

asyncio.run(main())
PY

echo
echo "===== RETRIEVAL TEST COMPLETE ====="
```

**VM 230 could fetch 100 events through the Relay, and all 100 had `agent_name`.** The flow Wazuh Manager → Indexer → Relay → AI Defense Manager is back.

# Closing Notes

In Part 74 we restarted the stopped Wazuh Manager and confirmed that events reach VM 230.

| Item | Result |
|---|---|
| Why there were 0 events | the Wazuh Manager had been `failed` since November 24 (API start failure), and no alerts were being created |
| What we found | PID files left with no process, and PID files pointing to PIDs reused by the Indexer (seven in all) |
| Fix | deleted only the seven PID files, tested the API on its own, then started the Manager once |
| Result | the Manager is `active (running)`, the 4 agents are `Active`, and VM 230 fetched 100 events |
| Remaining | what forcibly terminated the processes in the past start failures has not been identified |

In the next part, Part 75, we add tests for the edges of the Wazuh API and run real events through AI analysis.
