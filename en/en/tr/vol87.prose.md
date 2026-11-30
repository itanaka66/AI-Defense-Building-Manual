---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 87: Monitoring History and Detecting Failure and Recovery"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 87 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". The monitoring in Part 86 only reports the current state of the DB, Ollama and the Relay; there was no mechanism to keep past states or to detect consecutive failures and recoveries. Here we build one.

| Item | Details |
|---|---|
| History | new tables `dependency_monitor_history` (each result) and `dependency_monitor_state` (the current state) |
| Detection | `down` after two consecutive failures, `up` when it returns to normal |
| Audit log | one entry only when the state changes (not every time) |
| API | `/api/v1/dependencies/state` and others (`read` scope) |

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: The History and Detection Module

## 1.1 The Current Design

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

> **Run on: VM 230**

⟦C3⟧

`audit_logs` is meant for the history of operations, and it is not suitable for keeping large numbers of monitoring results every time. We create dedicated tables.

## 1.2 Building and Testing It

> **Run on: VM 230**

⟦C4⟧

The monitoring service makes the DB file itself `ReadOnlyPaths`, so as things stand it cannot write the history. First we create an independent module, `app/services/dependency_history.py`, that can be checked using only a test DB. The DB path is a required argument so that the production DB is not used by mistake.

> **Run on: VM 230**

⟦C5⟧

The 7 tests for saving history, detecting failure after consecutive failures, detecting recovery, and recording the audit log only when the state changes passed.

# Chapter 2: The History API

## 2.1 Building and Testing It

We leave the existing `/api/v1/dependencies` as it is and add APIs for viewing the history.

> **Run on: VM 230**

⟦C6⟧

All 6 became `404`.

## 2.2 Fixing the Router prefix

> **Run on: VM 230**

⟦C7⟧

The existing APIs set `/api/v1` as the router's `prefix`, but the new `dependencies.py` had no prefix. The actual URL became `/dependencies/state`, so `/api/v1/dependencies/state`, which the tests call, returned `404`.

> **Run on: VM 230**

⟦C8⟧

20 tests passed: 7 for the history service, 6 for the history API and 7 for the existing monitoring and CLI.

# Chapter 3: Keeping History from the Monitoring CLI

## 3.1 Integration Tests

> **Run on: VM 230**

⟦C9⟧

> **Run on: VM 230**

⟦C10⟧

The 3 integration tests passed, confirming that two consecutive failures give `down`, recovery gives `up`, and one audit log entry is kept at each change. All 233 pass. However, the `main()` run by the systemd timer still calls the read-only `run_monitor()`.

## 3.2 Adding --history-db

| Option | Behavior |
|---|---|
| No argument | read-only as before |
| `--history-db` | keeps history only in the specified DB |

> **Run on: VM 230**

⟦C11⟧

> **Caution:** This script changes only the CLI itself (`--history-db`); the 3 tests meant for the test file are not added. They are added in the next step.

> **Run on: VM 230**

⟦C12⟧

The 7 CLI tests passed.

> **Run on: VM 230**

⟦C13⟧

All 236 passed; the production DB is unchanged and the history tables have not been created yet. The timer's `ExecStart` has no `--history-db` either.

# Chapter 4: Putting It into Production

## 4.1 Compatibility with the Production Schema

> **Run on: VM 230**

⟦C14⟧

> **Run on: VM 230**

⟦C15⟧

| Item checked | Result |
|---|---|
| First failure | stays `unknown` |
| Second consecutive failure | `down` |
| Recovery | `down → up` |
| History | 9 rows |
| Audit log | 2 entries, for the failure and the recovery |

It also matched the production `audit_logs` schema (`reason` allows NULL).

## 4.2 Adding the Tables to the Production DB

We add the two history tables and the related indexes. Existing records are not changed, and at this stage history saving by the timer is not enabled yet.

> **Run on: VM 230**

⟦C16⟧

The two tables and two indexes were created, the existing audit log stayed at 4 entries, and the DB was 122,880 bytes, `ai-defense:ai-defense`, `600`.

## 4.3 Keeping History from the Timer

> **Run on: VM 230**

⟦C17⟧

We confirmed that the `ai-defense` user can read and write the DB. In a drop-in for the monitoring service, we add `--history-db` to `ExecStart` and remove `ReadOnlyPaths` (Part 86) to allow writes to the DB directory.

> **Run on: VM 230**

⟦C18⟧

## 4.4 Checking the Results of the Scheduled Run

> **Run on: VM 230**

⟦C19⟧

| Item checked | Result |
|---|---|
| systemd scheduled run | succeeded, exit code `0`, run as `ai-defense` |
| `--history-db` | specifies the production DB |
| History | 3 rows (latest 12:27:39 UTC on 2026-11-27) |
| DB, Ollama, Relay | `ready`, `reachable`, `reachable` |
| Audit log | still 4 entries (no state changes) |

# Closing Notes

In Part 87 we kept a history of the monitoring and made it possible to detect failures and recoveries.

| Item | Result |
|---|---|
| Module | `app/services/dependency_history.py` |
| Tables | `dependency_monitor_history` and `dependency_monitor_state` |
| Detection | `down` after two consecutive failures, `up` on recovery; audit log only on changes |
| CLI | keeps history only when `--history-db` is specified |
| Timer | a drop-in adds `--history-db` and records to the production DB |
| Tests | all 236 passed |

In the next part, Part 88, we build the foundation for notifying failures and recoveries (the notification Outbox).
