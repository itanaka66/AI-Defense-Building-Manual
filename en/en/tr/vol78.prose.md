---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 78: Approval Integration Tests and the Execution Gateway"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 78 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 77 we checked the approval API in isolation and made it possible to keep approval reasons. Here we do the following.

1. Confirm, in a way that fits how FastAPI 0.165.0 works, that the approval API routes are registered correctly
2. Add integration tests for the approval API that use a temporary SQLite and real token authentication
3. Confirm that approving and executing defensive actions are separate
4. Build the foundation for reserving an approved proposal for execution exactly once and recording the result (the execution gateway)
5. Add the execution record table `execution_records` to the production DB

The production service is still not restarted. Actual defensive actions such as firewall operations are not built.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

> **Caution:** The DB is `ai-defense:ai-defense`, `0600`, and `analysis_history.py` cannot be read by `aidefense` either. Running as `aidefense` wrongly shows things like "no backup". Run as root.

# Chapter 1: Checking the Approval API Routes

## 1.1 The Running Process

> **Run on: VM 230**

⟦C0⟧

The running process is still as started at 21:03 on November 24, before the code changes for the approval API (November 27).

## 1.2 Route Registration

> **Run on: VM 230**

⟦C1⟧

With `ROUTE_MATCH=PASS`, FastAPI 0.165.0's `_IncludedRouter` recognized both the approve and reject POST paths as `FULL`. Simply listing `app.routes` does not show the routes inside `_IncludedRouter` (as in Parts 57 and 72).

## 1.3 Whether Code Is Applied Automatically

> **Run on: VM 230**

⟦C2⟧

Uvicorn is started without `--reload` and without specifying workers (a single process), and systemd has no `ExecReload`. `Restart=on-failure` is a setting for restarting when it ends abnormally. Changing the source is not reflected in the running process.

# Chapter 2: Integration Tests for the Approval API

## 2.1 How the Tests Are Isolated

> **Run on: VM 230**

⟦C3⟧

> **Run on: VM 230**

⟦C4⟧

The existing tests are independent of the production DB, but the HTTP tests replace `decide_action` with a stand-in, so the path from the HTTP request to the actual record in SQLite had not been checked end to end.

Note that `api_tokens.py` holds its own `DB_PATH`, separate from `analysis_history.DB_PATH`, as of when it is loaded. In the tests, the DB paths of both modules are replaced with the same temporary DB.

## 2.2 Adding Integration Tests

We create only the new `tests/test_approval_integration.py`. There is no connection to the production DB, production tokens or the running service.

> **Run on: VM 230**

⟦C5⟧

| Test | Result |
|---|---|
| Approval with a real token | passed |
| Masking the reason and saving it in the audit log | passed |
| Rejecting a double approval of the same proposal (`409`) | passed |
| Rejection without a reason | passed |
| Rejecting a `read`-only token (`403`) | passed |

## 2.3 All Tests

> **Run on: VM 230**

⟦C6⟧

In 13 test files, **all 116 tests passed**.

## 2.4 Final Checks Before Deployment

> **Run on: VM 230**

⟦C7⟧

The approval API's POST routes, the requirement for the `approve` scope, the registration in `main.py`, the syntax of the five related files, the permissions of the approval-only token file, listening on `127.0.0.1:8000`, and the service state **all passed**.

# Chapter 3: The Execution Gateway

## 3.1 Whether Approval and Execution Are Separate

> **Run on: VM 230**

⟦C8⟧

**Approval processing and execution of defensive actions were separate.** `approvals.py` only calls `decide_action()`, and `action_approval.py` does just three things: update the proposal's state, update the approval record, and record the audit log in the same transaction. There is no processing that executes IP blocking or the like.

## 3.2 How the Data Is Structured

> **Run on: VM 230**

⟦C9⟧

> **Run on: VM 230**

⟦C10⟧

For each analysis, `save_analysis()` creates `analysis_runs` (the analysis result), `action_proposals` (proposal ID, target IP, TTL, state), `action_approvals` (approve or reject, approver, time) and `audit_logs` (the history of approvals and rejections). There are no columns or tables that manage the execution state.

## 3.3 Design

The execution state is managed as follows.

| Execution state | Meaning |
|---|---|
| `claimed` | the right to execute has been reserved |
| `executing` | being executed |
| `succeeded` | succeeded |
| `failed` | failed |

When reserving, always check the following.

- Both the approval record and the proposal record are `approved`
- A double reservation of the same proposal is prevented by a DB unique constraint and a transaction
- For IP blocking proposals, the global IP and TTL are checked again at reservation time
- The executor is checked to match and recorded in the audit

The gateway receives the DB connection as an argument and does not connect to the production DB on its own. At this stage, it does not connect to external commands, Wazuh or the firewall.

## 3.4 Building and Testing It

We create only two files: the new `app/services/execution_gateway.py` and `tests/test_execution_gateway.py`.

> **Run on: VM 230**

⟦C11⟧

The syntax check and all 15 tests on a temporary DB passed.

> **Run on: VM 230**

⟦C12⟧

All tests: **all 131 passed**, with no effect on the approval API, token management, the Wazuh integration or the analysis processing.

# Chapter 4: Adding the Execution Record Table to the Production DB

## 4.1 The Current DB

> **Run on: VM 230**

⟦C13⟧

`action_proposals` and `action_approvals` exist, `audit_logs.reason` has been applied, and `execution_records` did not exist yet. The backup from Part 77 was taken before the `reason` column was added, so it is not used as the backup before this migration.

## 4.2 Taking a Backup and Adding the Table

We take and check a new backup, then create only `execution_records`, exactly as defined in `execution_gateway.py`. Existing records, approval states, API tokens, code and systemd are not changed.

> **Run on: VM 230**

⟦C14⟧

| Item | Result |
|---|---|
| Backup before the migration | created; integrity passed |
| `execution_records` | created (10 columns) |
| SQLite `integrity_check` | `ok` |
| Foreign key check | no problems |
| Service | `active`, still PID 729, 0 restarts |

# Closing Notes

In Part 78 we added integration tests for the approval API and built the execution gateway.

| Item | Result |
|---|---|
| Approval API routes | registered correctly (`_IncludedRouter`) |
| Integration tests | 5 passed (real tokens, temporary DB) |
| Approval and execution | separate (approval only records) |
| Execution gateway | `claimed → executing → succeeded / failed`; 15 passed |
| Tests | all 131 passed |
| Production DB | added `execution_records` |

In the next part, Part 79, we build the part that connects the execution gateway to the production DB.
