---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 96: Building the Shadow Environment"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 96 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 95 we confirmed that the running API (PID 724) does not use the new code on disk. Here, to check the new code without stopping production, we build a verification environment separated from production (the shadow environment).

| Item | Production | Shadow |
|---|---|---|
| Listening | `127.0.0.1:8000` | `127.0.0.1:8001` (not exposed externally) |
| Source | `/opt/ai-defense-manager` | a copy such as `/var/tmp/ai-defense-manager-shadow/app` |
| DB | `/opt/ai-defense-manager/data/ai-defense.db` | `/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db` (a copy of the backup) |
| User | `ai-defense` | `ai-defense` |
| External connections | Ollama, Wazuh Relay, SMTP | all disabled (set to destinations that cannot be reached) |

The production process, port 8000, systemd settings and timers are not touched.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Investigating What Needs Separating

## 1.1 Listening and the DB Location

> **Run on: VM 230**

⟦C0⟧

The current API listens only on `127.0.0.1:8000`, and the Nginx, Caddy and HAProxy settings have no forwarding to port 8000.

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

The DB path is not an environment variable but hard-coded in `analysis_history.py`, and API token management uses the same `DB_PATH`. **Starting it with only the port changed to 8001 would connect to the production DB.** The monitoring history and the notification Outbox are designed to receive the DB path as an argument.

## 1.2 Processing at Startup and External Connections

> **Run on: VM 230**

⟦C3⟧

> **Run on: VM 230**

⟦C4⟧

> **Run on: VM 230**

⟦C5⟧

> **Run on: VM 230**

⟦C6⟧

The notification worker does not run when FastAPI starts; it runs as a separate CLI. The auxiliary services themselves are `inactive dead`, but the corresponding systemd timers are running and operate on the production DB.

| Processing | Interval |
|---|---:|
| Notification worker | 1 minute |
| Execution timeout watch | 1 minute |
| External dependency monitoring | 5 minutes |

In the API settings SMTP is disabled by default, but destinations for the Wazuh Relay and Ollama are configured.

> **Run on: VM 230**

⟦C7⟧

Threat analysis connects to Ollama over HTTP from `app/services/ai_analysis.py`, and the Wazuh integration connects to the Relay from `app/services/wazuh_relay.py`. In the shadow environment, we make sure neither connects unexpectedly.

## 1.3 Capacity and the Backup to Use

> **Run on: VM 230**

⟦C8⟧

There was 39 GB free, and the application source was about 560 KB (39 Python source files).

> **Caution:** The backups are `root:root`, `600`, so they cannot be read by the `ai-defense` user. Run the next step as root.

> **Run on: VM 230**

⟦C9⟧

The latest backup had `integrity_check = ok`, 196,608 bytes and 10 tables.

> **Caution:** This backup contains the hashes of the production API tokens (the 2 rows in `api_tokens`). Copying it as is into the shadow DB means tokens issued in production can also be used in the shadow environment. The shadow environment listens only on `127.0.0.1`, so it cannot be used from outside, but handle it with that in mind.

# Chapter 2: Building the Shadow Environment

## 2.1 Directories

> **Run on: VM 230**

⟦C10⟧

The application location is `root:ai-defense` and read-only; the DB location is `ai-defense:ai-defense` and writable.

## 2.2 Copying the Source and Switching the DB Path

The venv is not copied; the existing Python environment is used as is.

> **Run on: VM 230**

⟦C11⟧

79 files were copied and could be read by the `ai-defense` user. The DB path is defined in one place in `analysis_history.py`, and other modules import and use this `DB_PATH`, so changing it switches every DB user within the same copy. We change only this one line in the copy.

> **Run on: VM 230**

⟦C12⟧

It switched to the shadow DB path, and the production source kept the original path.

## 2.3 Copying the DB

> **Run on: VM 230**

⟦C13⟧

The shadow DB had `integrity_check` `ok`, 10 tables, row counts in every table matching the backup, and owner `ai-defense:ai-defense`.

## 2.4 Checks Before Starting

> **Run on: VM 230**

⟦C14⟧

> **Run on: VM 230**

⟦C15⟧

FastAPI's startup processing is only `initialize_database()` and `initialize_api_token_store()`, with no processing that automatically runs the notification worker or monitoring. `api/dependencies.py`, `api_tokens.py` and `readiness.py` use `analysis_history.DB_PATH` within the copy.

> **Run on: VM 230**

⟦C16⟧

At startup, the shadow DB gets table creation (`CREATE TABLE IF NOT EXISTS`), a check of `audit_logs.reason`, and `migrate_execution_schema()`. `execution_records` already has all 4 required states, so the migration function returns immediately and the table is not rebuilt.

# Chapter 3: Starting the Shadow API

We set the Ollama and Wazuh Relay destinations to `127.0.0.1:1` (a destination that cannot be reached), disable SMTP, and start it on `127.0.0.1:8001`.

> **Run on: VM 230**

⟦C17⟧

| Item | Result |
|---|---|
| PID | 21984 (user `ai-defense`) |
| Listening | `127.0.0.1:8001` |
| `/health` and `/ready` | both HTTP 200 |
| DB initialization at startup | succeeded, no errors |

> **Run on: VM 230**

⟦C18⟧

| Item checked | Result |
|---|---|
| Access to the shadow API without authentication | `401 Unauthorized` (`WWW-Authenticate: Bearer`) |
| Production API (port 8000) | HTTP 200 |
| Production PID 724 | still running |
| Shadow DB | `integrity_check=ok`, row counts unchanged |

# Closing Notes

In Part 96 we built a shadow environment separated from production.

| Item | Result |
|---|---|
| Location | `/var/tmp/ai-defense-manager-shadow` |
| DB | a copy of the latest backup (`ai-defense-shadow.db`) |
| DB path | only one line in `analysis_history.py` in the copy was changed |
| External connections | Ollama and the Wazuh Relay point to unreachable destinations; SMTP is disabled |
| Shadow API | `127.0.0.1:8001` (PID 21984), `/ready` is 200 |
| Production | PID 724 and port 8000 unchanged |

In the next part, Part 97, we use a verification token in the shadow environment and check the fifth agent's report over HTTP.
