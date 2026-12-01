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

⟦C0⟧

The Relay searches `https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search` inside VM 220 for events whose `timestamp` is within the specified time.

> **Run on: VM 220**

⟦C1⟧

> **Run on: VM 220**

⟦C2⟧

The Relay connects to the Indexer using the read-only account `ai-defense-reader` and a dedicated CA certificate.

## 1.2 Querying the Indexer Directly

Using the same credentials and TLS verification as the Relay, we search the Indexer from a temporary systemd unit. No settings or files are changed; only the search API is used.

> **Run on: VM 220**

⟦C3⟧

| Item checked | Result |
|---|---|
| HTTPS and authentication to the Indexer | succeeded (HTTP 200) |
| Search result for the last 24 hours | 0 |

The direct cause was not the Relay's conversion but **that there were no events in what the Indexer searches**.

## 1.3 The Wazuh Manager Has Stopped

> **Run on: VM 220**

⟦C4⟧

**The Wazuh Manager was in the `failed` state.** The Indexer is `active (running)`. The last updates of `alerts.json` and `alerts.log` were at 20:41 UTC on November 24, and no alerts had been created since then.

> **Run on: VM 220**

⟦C5⟧

In the start on November 24, the Manager's other components proceeded with startup, but at the end `wazuh-apid did not start correctly` appeared and the start of the Manager as a whole failed. The same failure happened more than once.

# Chapter 2: Investigating the Wazuh API Start Failure

## 2.1 The API Logs and Processes

> **Run on: VM 220**

⟦C6⟧

There was no `wazuh-apid` process, and nothing was listening on the API port `55000`. Without installing `strings`, we read the logs with the standard `grep -a`.

> **Run on: VM 220**

⟦C7⟧

The API was handling requests until 20:57:34 UTC on November 24. In the Manager start at 21:01:08 UTC, `wazuh-apid: Process 1587 not used by Wazuh, removing...` appeared, after which PID 1587 is recorded as `Killed`. There were no logs indicating a mistake in the API settings or a port conflict.

## 2.2 PID Files and OOM

> **Run on: VM 220**

⟦C8⟧

The PID files for the API's child processes remained from an old start at 07:18 on November 24. There was no OOM record (forced termination due to lack of memory) in the kernel log.

## 2.3 The API Settings and Dependency Packages

`-t` for `wazuh-apid` only reads and checks the configuration file without becoming a daemon.

> **Run on: VM 220**

⟦C9⟧

The exit code of `wazuh-apid -t` was `0`.

> **Run on: VM 220**

⟦C10⟧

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

⟦C11⟧

**Wazuh PID files pointed to PIDs reused by other processes that are running now.**

- `wazuh-authd-1633.pid` → now the Wazuh Indexer's Java process
- `wazuh-db-1649.pid` → now also the Wazuh Indexer's Java process

For the four API child processes and the PIDs of some Wazuh daemons, the processes did not exist.

## 3.2 How Startup Is Judged

> **Run on: VM 220**

⟦C12⟧

> **Run on: VM 220**

⟦C13⟧

`pstatus()` in `wazuh-control` only checks whether the PID in a PID file exists (`ps -p` and `kill -0`); it does not check whether that process is really a Wazuh daemon. If the Indexer's PID is mistaken for `wazuh-authd` or `wazuh-db`, those daemons may be wrongly judged to be already running.

Also, `checkpid()` reads the target daemons only when `/var/ossec/bin/.process_list` exists. This environment has no `.process_list`, so `checkpid()` effectively does nothing. Leftover PID files are not cleaned up automatically.

## 3.3 Checking Again

> **Run on: VM 220**

⟦C14⟧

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

⟦C15⟧

We confirmed that the seven files were gone and the Indexer process remained.

# Chapter 4: Restarting the Wazuh Manager

## 4.1 Trying the API on Its Own

Without starting the whole Manager, we run only the API in the foreground for up to 30 seconds and look directly at any error just before it ends. In this test, the RBAC database is checked (with permission adjustments or migration if needed), port `55000` is listened on temporarily, and the API's child processes and PID files are created temporarily.

> **Run on: VM 220**

⟦C16⟧

**The Wazuh API started correctly on its own.** The RBAC database check and the API initialization succeeded, it listened on `0.0.0.0:55000` and `[::]:55000`, and it returned `401` (as expected) to an unauthenticated request to `/`. After the 30-second limit, `Shutdown wazuh-apid server.` appeared.

> **Run on: VM 220**

⟦C17⟧

We confirmed that the API's main and worker processes started in the test did not remain and that nothing was listening on port `55000`. The Manager is still `failed`.

## 4.2 Starting the Manager Once

No settings are changed and no PID files are deleted by hand. `ai-defense-manager.service` is not touched.

> **Run on: VM 220**

⟦C18⟧

`systemctl start wazuh-manager` finished normally and the Manager became `active (running)`. The API properly became a daemon and is listening on port `55000`. The start log showed that before starting, the API judged the worker PID files left by the 4.1 test as "no process" and cleaned them up, then `Started wazuh-apid...`, and finally `Completed.`

> **Caution:** For the two start failures on November 24 (06:59 and 21:01 UTC), who forcibly terminated PID 1587 and the other processes could not be identified in the end (see the Missing Information Memo). The fix here was to clean up the leftover PID files and then restart.

## 4.3 Whether Alerts Are Being Created

> **Run on: VM 220**

⟦C19⟧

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

⟦C20⟧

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
