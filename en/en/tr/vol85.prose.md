---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 85: Running the Full Test Suite and Checking Readiness (/ready)"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 85 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". So far we have built into the AI Defense Manager analysis, approval, the execution gateway, recovery, the Wazuh integration and watching for execution timeouts. Here we do the following.

1. Review the current implementation and tests, and run all tests in the correct Python environment
2. Identify what is missing for production operation: monitoring, failure detection and notification
3. Add `/ready`, which reports that the DB is ready for use, separately from the process being alive (`/health`)

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: The Current Implementation and Tests

## 1.1 Reviewing the Implementation

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

Both the analysis API and the Wazuh API returned a response with the proposal (`proposal`), correlation (`correlation`) and the server-side defense decision (`policy_decision`), and the history was saved as `pending`, `rejected` or `not_required` based on the defense decision (Part 72).

## 1.2 Testing with the Correct Python

Ubuntu has no command called `python`, and the system Python 3.12.3 does not have `pydantic`. We test in the same virtual environment as the service (`/opt/ai-defense-manager/venv`).

> **Run on: VM 230**

⟦C2⟧

> **Run on: VM 230**

⟦C3⟧

The 12 tests for the defense decision, history saving and the orchestration agent passed. We confirmed that the AI's recommendation alone does not become an executable action; the server-side defense decision and human approval are required.

## 1.3 The Overall Structure and All Tests

> **Run on: VM 230**

⟦C4⟧

> **Run on: VM 230**

⟦C5⟧

All 207 passed. `StarletteDeprecationWarning` is a warning, not a failure.

# Chapter 2: What Is Missing for Operations

> **Run on: VM 230**

⟦C6⟧

> **Run on: VM 230**

⟦C7⟧

| Item | Current state |
|---|---|
| API routers | four: analysis, Wazuh, approval and recovery |
| systemd | the main service, the execution timeout watch and FSS verification |
| Monitoring of external services, notification, heartbeat | none |
| `/health` | only returns a fixed `status: ok` and the version; it might answer healthy even when the DB is unusable |

Leaving the existing `/health` unchanged, we separate being alive (liveness) from being ready for use (readiness).

# Chapter 3: Adding /ready

## 3.1 How the DB Is Organized

> **Run on: VM 230**

⟦C8⟧

> **Run on: VM 230**

⟦C9⟧

The analysis history, approvals, API tokens and execution records are all in a single SQLite DB (`ai-defense.db`). The readiness check does not call the existing `_connect()` or `initialize_database()` (because they apply the usual connection settings and initialization). It uses a separate read-only connection dedicated to monitoring (SQLite `mode=ro`).

> **Run on: VM 230**

⟦C10⟧

The production DB had all 7 required tables, and the read-only connection also succeeded.

## 3.2 Building and Testing It

| Item | Details |
|---|---|
| `/health` | unchanged (whether the process is alive) |
| `/ready` | new; opens the DB with `mode=ro`, returns `200` if the required tables exist, and `503` if the DB is missing or tables are missing |
| Authentication | unchanged |

> **Run on: VM 230**

⟦C11⟧

The 3 readiness tests (DB missing, required tables missing, all present) passed. They were checked using only a temporary DB.

## 3.3 All Tests and an HTTP Check

> **Run on: VM 230**

⟦C12⟧

All 210 passed, `/health` returned `200` (`status: ok`) and `/ready` returned `200` (`status: ready`).

> **Caution:** The `TestClient` used in this check runs the application's lifespan, so `initialize_database()` and `initialize_api_token_store()` were run **against the production DB**. Using `TestClient` as a context manager runs the lifespan (Part 72).

## 3.4 Checking the Production DB

> **Run on: VM 230**

⟦C13⟧

| Table | Rows |
|---|---:|
| `analysis_runs` | 4 |
| `analysis_evidence` | 28 |
| `action_proposals` | 4 |
| `action_approvals` | 4 |
| `audit_logs` | 4 |
| `api_tokens` | 2 |
| `execution_records` | 0 |

All 7 tables were present, and the row counts showed nothing abnormal.

# Closing Notes

In Part 85 we reviewed all the tests and added `/ready`.

| Item | Result |
|---|---|
| All tests | 210 passed |
| `/health` | whether it is alive (unchanged) |
| `/ready` | checks the DB read-only (`200`, `503`) |
| Production DB | all 7 tables are present |
| Production service | not restarted (`/ready` is not yet in the running process) |

In the next part, Part 86, we build a mechanism to monitor Ollama and the Wazuh Relay.
