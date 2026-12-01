---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 77: Verifying the Approval API in Isolation and Recording Approval Reasons"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 77 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 76 we built the mechanism for approving and rejecting action proposals, and a token just for approval. In the original build, we proceeded on condition that the production `ai-defense-manager.service` is **not restarted**. Here we do the following.

1. Confirm that the running API does not include the approval API
2. Check the approval API over HTTP in a process separate from production, on a separate port, with a temporary DB
3. Add tests for the API token lifecycle (expiry, revocation and so on)
4. Make it possible to keep approval and rejection reasons in the audit log, and add a column to the production DB

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Checking the Running API

## 1.1 The Process and the Source

> **Run on: VM 230**

⟦C0⟧

| Item | State |
|---|---|
| Uvicorn PID | `729` (still as started at 21:03 UTC on November 24, 0 restarts) |
| Listening | `127.0.0.1:8000` |
| Approval API source | updated on November 27, registered in `main.py` |

## 1.2 Whether the Routes Exist

> **Run on: VM 230**

⟦C1⟧

`/openapi.json` was `404`.

> **Run on: VM 230**

⟦C2⟧

`app/main.py` has `docs_url=None`, `redoc_url=None` and `openapi_url=None`, a setting that deliberately does not publish the OpenAPI specification (Part 57). `404` is the correct behavior. So we access the approval API directly without authentication. If the route exists and authentication applies, the result is `401`; if not, `404`.

> **Run on: VM 230**

⟦C3⟧

| Check | Result |
|---|---|
| `/health` | `200` |
| `/approve` | `404` |
| `/reject` | `404` |

**The running process (PID 729) is still as started on November 24 and has not loaded the approval API added on November 27.** To use it in production, it must be applied to a new process.

# Chapter 2: Checking the Approval API in Isolation

## 2.1 How the DB Location Is Set

> **Run on: VM 230**

⟦C4⟧

> **Run on: VM 230**

⟦C5⟧

`analysis_history.DB_PATH` is a fixed path and cannot be switched with an environment variable. Also, approvals and API tokens each have their own DB connection function. Simply starting Uvicorn on a different port could connect to the production DB. So before loading the application, we replace `app.services.analysis_history.DB_PATH` with a temporary DB. Then the analysis history, approval records, API token authentication and audit log all use the temporary DB.

## 2.2 Starting and Checking in Isolation

| Item | Production | Isolated environment |
|---|---|---|
| Listening | `127.0.0.1:8000` (PID 729) | `127.0.0.1:18000` |
| DB | production DB | newly created under `/tmp` |
| Tokens | production tokens | temporarily issued `approve`-only and `read`-only tokens |

When finished, we stop the isolated Uvicorn process and delete the temporary directory. Secret values and the contents of the production DB are not displayed. No defensive actions are taken.

> **Run on: VM 230**

⟦C6⟧

| Item checked | Result |
|---|---|
| No authentication | `401` |
| Approving with the `read` scope | `403` |
| Approving with the `approve` scope | `200` |
| Double decision | `409` |
| Rejecting | `200` |
| Nonexistent proposal | `404` |

**All 6 items passed.** The isolated Uvicorn stopped, and the temporary DB and files were deleted. The production service (PID 729) did not change.

# Chapter 3: Token Lifecycle Tests

## 3.1 Approval Records and Tokens

> **Run on: VM 230**

⟦C7⟧

> **Run on: VM 230**

⟦C8⟧

The approval HTTP tests replace `verify_token` with a stand-in, so checks of expiry, revocation and scope against a real token DB were not guaranteed. There was also no `tests/test_api_tokens.py`.

## 3.2 Adding Tests

Two files change: `app/cli/api_tokens.py` (add `approve` to the help text) and the new `tests/test_api_tokens.py`. The tests use a temporary SQLite and check with the real `verify_token()`. The production DB and issued tokens are not accessed.

> **Run on: VM 230**

⟦C9⟧

| Item | Result |
|---|---|
| Added tests | 12 passed |
| All tests | 104 passed |

What was checked: authentication with a correct token; rejection for insufficient scope, expired tokens, revoked tokens, malformed tokens and mismatched secrets; rejection of issuance with wrong scopes or validity; safety of revoking twice; no secret values in the list; and the addition of `approve` to the CLI help.

# Chapter 4: Keeping Approval Reasons in the Audit Log

## 4.1 The Current Audit Log

> **Run on: VM 230**

⟦C10⟧

> **Run on: VM 230**

⟦C11⟧

The current audit log keeps only the time, the operator (token ID), the kind of operation and the target proposal ID; there was no column to store approval or rejection reasons.

## 4.2 Design

- Add `audit_logs.reason` (NULL allowed)
- For existing DBs, perform a migration that only adds the column with `ALTER TABLE`, keeping existing records as they are
- Add an optional `reason` (up to 1,000 characters) to the approve and reject API
- Mask the reason with the existing `sanitize_analysis_text()` before saving (to prevent Bearer tokens, secrets, email addresses, IP addresses and so on from getting in)
- Continue to accept requests without a reason, as before
- Update the state and save the reason in a single transaction, as now

Four files change: `analysis_history.py` (migration), `action_approval.py` (masking and saving the reason), `approvals.py` (reason input) and `tests/test_action_approval.py`. The migration is checked with a temporary SQLite.

## 4.3 Implementing It

> **Run on: VM 230**

⟦C12⟧

The tests for saving the reason and for the migration on a temporary DB passed, but in one place in `app/api/approvals.py` the newline `\n` was written into the source as literal characters rather than a real newline, causing a syntax error. We fix just that spot.

> **Run on: VM 230**

⟦C13⟧

| Item | Result |
|---|---|
| Python syntax check | passed |
| Approval feature tests | 24 passed |
| All tests | **111 passed** |
| Migration from the old DB schema, rerunning the migration (same result every time) | passed |
| Masking of the reason | passed |

## 4.4 Checking the Production DB

> **Run on: VM 230**

⟦C14⟧

| Item | Result |
|---|---|
| DB | `/opt/ai-defense-manager/data/ai-defense.db` (`ai-defense:ai-defense`, `600`, 90,112 bytes) |
| WAL and SHM | none |
| Existing backups | none |
| `audit_logs.reason` | not yet |

## 4.5 Taking a Backup Before the Migration

We make a consistent copy with SQLite's online backup feature. The original DB is only read; it is not stopped or restarted.

> **Run on: VM 230**

⟦C15⟧

The backup is `/root/ai-defense-manager-backups/ai-defense-pre-audit-reason-20261127.db` (90,112 bytes, `root:root`, `0600`; the directory is `0700`), and SQLite's integrity check also passed.

## 4.6 Adding the Column to the Production DB

The SQL to run is the following single statement.

⟦C16⟧

> **Run on: VM 230**

⟦C17⟧

| Item | Result |
|---|---|
| Backup exists | passed |
| Migration | applied |
| `reason` column | present (`TEXT`, NULL allowed) |
| SQLite integrity check | passed |
| DB owner and permissions | `ai-defense:ai-defense`, `600` |
| Service | `active (running)`, 0 restarts |

No SQL that changes existing records was run. The DB size also remains 90,112 bytes.

# Closing Notes

In Part 77 we checked the approval API in isolation and made it possible to keep approval reasons.

| Item | Result |
|---|---|
| Running API | PID 729 still runs the old code (`/approve` and `/reject` are `404`) |
| Isolated check | all 6 items passed on `127.0.0.1:18000` with a temporary DB |
| Token lifecycle tests | 12 passed |
| Approval reasons | added `audit_logs.reason`, saved after masking; the column was added to the production DB |
| Tests | all 111 passed |

In the next part, Part 78, we add integration tests for the approval API and build the foundation for executing approved proposals (the execution gateway).
