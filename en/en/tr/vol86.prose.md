---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 86: Monitoring Ollama and the Relay"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 86 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 85 we built `/ready`, which reports whether the DB is ready for use. However, if Ollama or the Wazuh Relay is down, the API itself may return `200` while analysis and fetching events are impossible. Here we build a mechanism to monitor the external services.

| Item | Details |
|---|---|
| What is monitored | the SQLite DB, Ollama (`192.168.0.180:11434`) and the Wazuh Relay (`192.168.0.220:8765`) |
| How it is checked | Ollama with the model list API (`/api/tags`, no inference); the Relay with an authenticated alert fetch (at most 1) |
| API | `/dependencies` (requires the `read` scope); destination IPs and credentials are not returned |
| Scheduled runs | a dedicated CLI and a systemd timer (every 5 minutes, as the `ai-defense` user) |

The existing analysis, approval and execution processing and the existing timers are not changed.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root. If the prompt has become `aidefense@...`, go back to root)

# Chapter 1: Building the Monitoring Components

## 1.1 How Connections Currently Work

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

> **Run on: VM 230**

⟦C3⟧

Authentication is already in place with the existing Bearer tokens and scopes, so the monitoring API also uses the `read` scope. `/health` (alive?) and `/ready` (DB readable?) stay as they are, and `/dependencies` returns the DB, Ollama and the Relay together.

## 1.2 Building the Monitoring Service

We create the new `app/services/dependency_monitor.py` and its tests. The tests replace HTTP communication with stand-ins and do not connect to the real external services.

> **Run on: VM 230**

⟦C4⟧

The 6 basic tests (`ok` if everything is normal, `degraded` on an Ollama timeout or a DB problem, and so on) passed.

## 1.3 Building the Monitoring API

> **Run on: VM 230**

⟦C5⟧

The 4 authentication tests for the monitoring API and the 35 existing API tests passed. `/dependencies` requires the `read` scope; no authentication or an invalid token gives `401`. The response contains no destination IPs, Bearer tokens or credentials.

> **Run on: VM 230**

⟦C6⟧

All 213 passed.

## 1.4 Checking with Real Connections

> **Run on: VM 230**

⟦C7⟧

| Monitored | State | Response time |
|---|---|---:|
| SQLite DB | normal | 5 ms |
| Ollama | normal | 141 ms |
| Wazuh Relay | normal | 431 ms |

# Chapter 2: The Scheduled CLI and Timer

## 2.1 Not Adding It to an Existing Timer

> **Run on: VM 230**

⟦C8⟧

> **Run on: VM 230**

⟦C9⟧

The service of the existing `ai-defense-execution-timeout.timer` (Part 83) has `PrivateNetwork=yes`, so it is not suitable for monitoring that connects externally. We use an independent CLI and a dedicated timer. Results go to the systemd journal; nothing is written to the DB and no new credentials are issued.

> **Run on: VM 230**

⟦C10⟧

We confirmed that the `ai-defense` user can read the Relay's CA certificate and token (`root:ai-defense`, `640`).

## 2.2 Building the CLI

> **Run on: VM 230**

⟦C11⟧

The 4 CLI tests passed. If everything is normal the exit code is `0`; if anything is abnormal, the result is invalid or an exception occurs, it is `1`, and even on exceptions no internal information or credentials are printed.

## 2.3 Creating the Service and Timer

> **Run on: VM 230**

⟦C12⟧

> **Run on: VM 230**

⟦C13⟧

We created `ai-defense-dependency-monitor.service` (oneshot) and `ai-defense-dependency-monitor.timer` (every 5 minutes), and confirmed with `systemd-analyze verify` that there are no errors.

## 2.4 Enabling the Timer

> **Run on: VM 230**

⟦C14⟧

> **Run on: VM 230**

⟦C15⟧

In the first run, Ollama and the Relay were normal, but **only the DB became `not_ready`**. It was normal when run as root, so it is not a problem with the DB itself.

# Chapter 3: Fixing the Failure in Monitoring the DB

## 3.1 Investigating the Cause

> **Run on: VM 230**

⟦C16⟧

> **Run on: VM 230**

⟦C17⟧

> **Run on: VM 230**

⟦C18⟧

The DB is in WAL mode and uses auxiliary files called `ai-defense.db-shm` and `ai-defense.db-wal`. The monitoring service has `ProtectSystem=strict`, which made the DB directory read-only, and `ReadWritePaths` was empty. SQLite could not create the auxiliary files and failed with `unable to open database file` at the stage of reading the table list.

> **Caution:** SQLite's `immutable=1` would allow reading, but it does not treat unapplied WAL data the same way as a normal connection, so the monitoring result could disagree with the actual DB. We do not adopt it. Also, SQLite may delete the auxiliary files when it closes the connection, so specifying `ReadWritePaths` for each file cannot be used either.

## 3.2 Checking with a Temporary Unit

`check_database_readiness()` restricts itself to read-only twice over, with SQLite `mode=ro` and `PRAGMA query_only=ON`. We check with a temporary unit in which the DB directory is writable (for the auxiliary files) and only the DB file itself is read-only.

> **Run on: VM 230**

⟦C19⟧

It became `READINESS: True`.

> **Run on: VM 230**

⟦C20⟧

The size (122,880 bytes), modification time, and owner and permissions (`ai-defense:ai-defense`, `600`) of the DB file itself were unchanged, and no auxiliary files were left behind.

## 3.3 Adding the Settings

We add the following two lines to the monitoring service as a drop-in. The existing service definition is not edited directly.

⟦C21⟧

> **Run on: VM 230**

⟦C22⟧

With `ProtectSystem=strict` kept, the DB directory now allows writes for the auxiliary files, and the DB file itself is read-only. The API service has not been restarted.

## 3.4 Checking the Next Scheduled Run

The failure of the run before the settings were applied stays on display, so we wait for the next scheduled run after applying them before checking (we do not run it by hand).

> **Run on: VM 230**

⟦C23⟧

| Monitored | State | Response time |
|---|---|---:|
| SQLite DB | normal | 6 ms |
| Ollama | normal | 124 ms |
| Wazuh Relay | normal | 33 ms |

In the scheduled run at 12:01:29 UTC on 2026-11-27, all three became normal.

# Closing Notes

In Part 86 we built a mechanism to monitor the external services.

| Item | Result |
|---|---|
| Monitoring service and API | `dependency_monitor.py`, `/dependencies` (`read`) |
| Scheduled runs | `ai-defense-dependency-monitor.timer` (every 5 minutes, `ai-defense`) |
| Failure monitoring the DB | because of the WAL auxiliary files, a drop-in makes the DB directory writable and the DB file read-only |
| Tests | all 213 passed |
| Result | the DB, Ollama and the Relay are all normal |

In the next part, Part 87, we keep a history of the monitoring results and make it possible to detect consecutive failures and recoveries.
