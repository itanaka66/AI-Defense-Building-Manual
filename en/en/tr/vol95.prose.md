---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 95: The Mismatch Between the Running API and the Code on Disk"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 95 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 94 we built SecurityReportAgent, but the running API service has not been restarted. Here we examine, without restarting the service, whether the running API uses the new code. We also carry out the checks before putting it into production (DB backup, syntax, routes, dependency packages).

Apart from creating one backup, every step in this part is read-only.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root; depending on the step, run as the `ai-defense` user from root with `runuser -u ai-defense`)

# Chapter 1: Examining the Running API

## 1.1 `/openapi.json` and `/ready`

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

`/openapi.json` was 404. `app/main.py` specifies `docs_url=None`, `redoc_url=None` and `openapi_url=None`, a design that does not publish OpenAPI, so this is the correct behavior.

> **Run on: VM 230**

⟦C2⟧

> **Run on: VM 230**

⟦C3⟧

`/health` was 200, but `/ready` (built in Part 85), which is defined in `app/main.py` on disk, was 404 in the running API.

## 1.2 Start Time and Update Times

> **Run on: VM 230**

⟦C4⟧

| Target | Time (UTC) |
|---|---|
| Start of the running service (PID 724) | November 27, 10:49 |
| Update of `app/main.py` | November 27, 11:38 |
| Update of the fifth agent's files | November 27, 21:16 |

The source code had been updated after the running service started.

> **Run on: VM 230**

⟦C5⟧

> **Run on: VM 230**

⟦C6⟧

Python normally reads `.py` files without memory-mapping them, so the process's memory map does not reveal which sources were read. The service is a single Uvicorn process (PID 724) managed by systemd, with DoS countermeasures such as `--limit-concurrency 8`, `Restart=on-failure`, and a 90-second grace period when stopping.

## 1.3 DB Processing at Startup

We check in advance what would happen to the DB on a restart.

> **Run on: VM 230**

⟦C7⟧

> **Run on: VM 230**

⟦C8⟧

`api_tokens` and others use `CREATE TABLE IF NOT EXISTS`, so normal initialization keeps the existing DB. The migration of `execution_records` rebuilds the table while keeping the data, in a `BEGIN IMMEDIATE` transaction (Part 79).

> **Run on: VM 230**

⟦C9⟧

The production DB was 192,512 bytes, with `execution_records` present and all required state constraints in place.

## 1.4 Routes and Authentication

> **Run on: VM 230**

⟦C10⟧

> **Run on: VM 230**

⟦C11⟧

The report goes into the responses of `POST /api/v1/analysis` (`analyze` scope) and `POST /api/v1/wazuh/analyze`. Authentication is `Authorization: Bearer ...`; tokens are not stored in plain text and are matched by SHA-256 hash.

# Chapter 2: Refreshing the DB Backup

> **Run on: VM 230**

⟦C12⟧

> **Run on: VM 230**

⟦C13⟧

The latest daily backup was at 20:24 UTC and the production DB was updated at 21:26 UTC. The backup does not contain the latest state of the production DB.

> **Run on: VM 230**

⟦C14⟧

> **Run on: VM 230**

⟦C15⟧

The DB was `wal`, `integrity_check` was `ok`, and it was `ai-defense:ai-defense`, `600`. The backup history showed two failures during the work in Part 93 (readonly database at 20:17:39, and changing the owner of the WAL file at 20:23:24), followed by successes at 20:19:01 and 20:24:30. Before putting it into production, we create one new backup.

> **Run on: VM 230**

⟦C16⟧

The backup `ai-defense-20261127T213153Z.db` (196,608 bytes) was created, with `Result=success` and exit status `0`.

> **Run on: VM 230**

⟦C17⟧

The production DB and the latest backup both had `integrity_check` `ok`, and the number of tables (10, excluding internal tables) and each table's row count matched.

# Chapter 3: Checks Before Putting It into Production

## 3.1 File Permissions and Import

> **Run on: VM 230**

⟦C18⟧

> **Run on: VM 230**

⟦C19⟧

As the same `ai-defense` user as the production service, `SecurityReportAgent`, `SecurityAnalysisOrchestrator` and `SecurityReport` could be imported and created.

## 3.2 Files Changed After Startup

> **Run on: VM 230**

⟦C20⟧

> **Run on: VM 230**

⟦C21⟧

After PID 724 started (10:49:21 UTC on November 27), the following files were updated. **Not only the fifth agent, but also the monitoring, notification and `/ready` changes are not in the running process.**

- `app/services/readiness.py`
- `app/services/dependency_monitor.py`
- `app/main.py`
- `app/api/dependencies.py`
- `app/services/dependency_history.py`
- `app/services/notification_outbox.py`
- `app/services/smtp_notification.py`
- `app/core/config.py`
- `app/services/notification_worker.py`
- the fifth agent's four files

The monitoring (Parts 86–87) and the notification worker (Part 92) run from systemd timers as CLIs separate from the API process, so they run with the new code on disk.

## 3.3 Syntax Check

> **Run on: VM 230**

⟦C22⟧

> **Run on: VM 230**

⟦C23⟧

Reading as the `ai-defense` user and compiling in memory, we confirmed that the syntax of all 15 files in total is correct (no `.pyc` is written).

## 3.4 Loading Settings and Routes

> **Run on: VM 230**

⟦C24⟧

As in Part 78, in FastAPI 0.165.0 routers registered with `include_router()` are processed lazily as `_IncludedRouter` and do not show up when simply listing `app.routes`, so we trace the internals to check.

> **Run on: VM 230**

⟦C25⟧

All three, `POST /api/v1/analysis`, `GET /api/v1/wazuh/events` and `POST /api/v1/wazuh/analyze`, were found.

> **Caution:** This script prints `ALL_EXPECTED_FOUND` as `False`. That is because `route.path` already includes the prefix and the script adds the prefix again before comparing; it is a mistake on the script's side.

## 3.5 The Authentication Entry Point and the Response Model

> **Run on: VM 230**

⟦C26⟧

All three were `401 EXPECTED`, and unauthenticated requests did not proceed to analysis or fetching from Wazuh.

> **Run on: VM 230**

⟦C27⟧

The results were `RESPONSE_MODEL_HAS_REPORT: True`, `REPORT_MODEL_FIELDS: 18` and `REPORT_AGENT_IMPORT: OK`.

## 3.6 Creating a Report and Converting It to JSON

Without using the production DB, we create test events and analysis results only in memory.

> **Run on: VM 230**

⟦C28⟧

> **Run on: VM 230**

⟦C29⟧

Creating the report, converting it to JSON and the JSON round trip all passed, and the number of events, evidence IDs, severity and policy decision were consistent.

## 3.7 The Production State and Dependency Packages

> **Run on: VM 230**

⟦C30⟧

`/health` was 200, the three APIs were 401 without authentication, PID 724 and its start time were unchanged, and the service remained `active`.

> **Run on: VM 230**

⟦C31⟧

| Package | Installed version | `requirements.lock` |
|---|---:|---|
| FastAPI | 0.165.0 | matches |
| Starlette | 1.10.0 | matches |
| Pydantic | 2.14.4 | matches |
| pydantic-settings | 2.16.3 | matches |
| Uvicorn | 0.54.0 | matches |
| HTTPX | 0.28.1 | matches |

`pip check` reported `No broken requirements found.` The pip cache warning is because the `ai-defense` user cannot write to the cache directory, and does not affect the result.

# Closing Notes

In Part 95 we confirmed that the running API does not use the new code on disk, and completed the checks before putting it into production.

| Item | Result |
|---|---|
| Running API | PID 724 (started 10:49 UTC on November 27), `/ready` is 404; changes made after startup are not in it |
| DB | created a new backup, matching production |
| Syntax, import, routes, authentication entry point | all normal |
| Response model | includes `report` (18 fields) |
| Dependency packages | match `requirements.lock`; `pip check` is normal |
| Deployment to production | not yet (the service has not been restarted) |

In the next part, Part 96, to check the new code without stopping production, we build an isolated verification environment (the shadow environment).
