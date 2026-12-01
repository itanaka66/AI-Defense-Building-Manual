---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 79: Connecting the Execution Gateway to the Production DB and Hardening It"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 79 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 78 we built the execution gateway and the `execution_records` table in the production DB. Here we do the following.

1. Check the connection functions for using the execution gateway with the production DB, and its inclusion in DB initialization
2. Make it re-check the approval state and the approved content (action type, IP, TTL) when execution starts
3. Identify what is missing from the execution flow (cancellation, timeout, recovery), and build a DB migration that adds execution states

The tests use only a temporary SQLite; there is no migration of the production DB, no defensive action and no service restart.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

> **Caution:** Run the check commands after moving to `/opt/ai-defense-manager`. In the original build, the working directory was left at `/root` once and every file search failed. Also, pasting a long command all at once sometimes mixed up the output.

# Chapter 1: Adding Production DB Connections to the Gateway

## 1.1 The Current Design

> **Run on: VM 230**

⟦C0⟧

The existing `_connect()` sets `sqlite3.Row`, foreign key constraints and a 5-second wait (busy timeout). The gateway's transaction design can be used as the foundation for connecting to the production DB.

## 1.2 Adding Connection Functions and Initialization

Three files change: `app/services/execution_gateway.py` (three connection functions for the production DB), `app/services/analysis_history.py` (create `execution_records` in `initialize_database()`) and `tests/test_execution_gateway.py`.

> **Run on: VM 230**

⟦C1⟧

> **Caution:** In the original build, checking afterwards showed that the changes had already been applied to the three files. This script first checks that it matches the original source, so if it is rerun on the already-applied state, it stops without writing anything.

## 1.3 Checking That It Was Applied

> **Run on: VM 230**

⟦C2⟧

We confirmed that `initialize_database()` includes the processing that creates `EXECUTION_SCHEMA`, and that `execution_gateway.py` has the three functions for the production DB.

> **Run on: VM 230**

⟦C3⟧

| Item | Result |
|---|---|
| Python compile | passed |
| Execution gateway tests | 17 passed |
| All tests | **133 passed** |
| Re-running initialization of a temporary DB (same result every time) | passed |

# Chapter 2: Re-checking When Execution Starts

## 2.1 Safety Audit

Before adding real defensive actions, we check prevention of rewriting after approval, revocation of approval, interruption and recovery of execution, and test coverage.

> **Run on: VM 230**

⟦C4⟧

> **Run on: VM 230**

⟦C5⟧

| Problem | Details |
|---|---|
| Approval is not re-checked when execution starts | `start_execution()` looks only at `execution_records`; even if the proposal or approval state changes, it may proceed to `executing` |
| The approved content is not compared with the execution content | `claim_execution()` copies the IP, TTL and action type into the execution record, but `start_execution()` does not check that they match the original proposal |
| No revocation of approval | there is only approve and reject; an approved proposal cannot be withdrawn |

## 2.2 Adding the Re-checks

The DB schema is not changed; only `app/services/execution_gateway.py` and `tests/test_execution_gateway.py` change.

> **Run on: VM 230**

⟦C6⟧

| Item | Result |
|---|---|
| Execution gateway tests | 22 passed |
| All tests | **138 passed** |

When execution starts, it now re-checks the following.

1. Both the proposal and the approval are still `approved`
2. Human approval is still required
3. The action type, target IP and TTL match the execution record made at reservation time
4. If a check fails, the execution state is left as `claimed`

# Chapter 3: Adding Execution States

## 3.1 What Is Missing

> **Run on: VM 230**

⟦C7⟧

| Issue | Now | Needed |
|---|---|---|
| Cancelling execution | none | withdrawing `claimed` and `executing` |
| Revoking approval | none | linking the approval state and the execution state |
| Timeouts | none | detecting execution deadlines and abnormal ends |
| Recovery | none | recovering records left in `executing` |
| Automatic release when the TTL ends | none | a scheduler that lifts blocks, and failure handling |
| Verifying execution results | only records what the caller reports | compare with the result of the external execution |

In particular, `finish_execution()` does not check whether the actual firewall operation succeeded. If the caller reports success, it becomes `succeeded`. We first widen the execution state model.

## 3.2 The DB Constraint

> **Run on: VM 230**

⟦C8⟧

`execution_records.status` had an SQLite `CHECK` constraint.

⟦C9⟧

Adding `cancelled` and the like only in the Python code would have the DB reject the update. SQLite's `ALTER TABLE` cannot change the constraint, so we migrate by rebuilding the table.

## 3.3 Building the Migration and Testing It on a Temporary DB

We newly allow `cancel_requested` (a request to stop), `cancelled` (withdrawn), `timed_out` (timed out) and `recovery_required` (recovery needed). The existing four states and all records are kept. Three files change: `execution_gateway.py` (state definitions, the table-rebuild migration, prevention of double migration), `analysis_history.py` (call the migration during initialization) and `tests/test_execution_gateway.py`.

> **Run on: VM 230**

⟦C10⟧

| Item | Result |
|---|---|
| Migration tests | 6 passed |
| Execution gateway tests | 28 passed |
| All tests | **144 passed** |

We confirmed that existing records and timestamps are kept, that the new four states can be registered, that invalid states are rejected, foreign key consistency, tolerance of double migration, and rollback when the migration fails. **The production DB has not been migrated yet.**

# Closing Notes

In Part 79 we put the execution gateway into a form usable with the production DB and hardened it.

| Item | Result |
|---|---|
| Production DB connection | three connection functions, and creating `execution_records` during initialization |
| When execution starts | re-checks the approval state and that the action type, IP and TTL match |
| Execution states | added `cancel_requested`, `cancelled`, `timed_out` and `recovery_required` (checked on a temporary DB) |
| Tests | all 144 passed |

In the next part, Part 80, we build the processing for cancellation, timeouts and recovery.
