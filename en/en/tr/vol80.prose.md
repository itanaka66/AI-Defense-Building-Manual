---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 80: Cancelling, Timing Out and Recovering Executions"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 80 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 79 we built a migration that adds `cancel_requested`, `cancelled`, `timed_out` and `recovery_required` to the execution states. Here we build the processing that moves executions into these states.

1. Cancelling an execution (withdrawing one not yet started, and requesting that a running one stop)
2. Detecting timeouts (without assuming that a running execution has "stopped")
3. Processing whereby the person in charge resolves an execution that has become `recovery_required`, giving a reason

Only `app/services/execution_gateway.py` and `tests/test_execution_gateway.py` change. The tests use only a temporary SQLite and do not touch the production DB, the API, services or external defensive actions.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root; run after moving to `/opt/ai-defense-manager`)

# Chapter 1: Cancelling an Execution

## 1.1 Design

Cancellation is split into two steps, because a stop request alone cannot confirm that the external processing has stopped.

| Current state | After cancellation | Condition |
|---|---|---|
| `claimed` (not started) | `cancelled` | — |
| `executing` (running) | `cancel_requested` | only records the stop request |
| `cancel_requested` | `cancelled` | only when the same executor confirms the stop |
| Finished states | rejected | — |

Cancellation requests and confirmations are kept in the audit log, and operations by anyone other than the executor are rejected.

## 1.2 Checking the Current Design

> **Run on: VM 230**

⟦C0⟧

## 1.3 Building and Testing It

> **Run on: VM 230**

⟦C1⟧

| Item | Result |
|---|---|
| Python compile | passed |
| Cancellation tests | 10 passed |
| All tests | **154 passed** |

> **Caution:** At this stage, there is no mechanism that proves the executor really stopped the external processing. It records the confirmation the executor reports.

# Chapter 2: Timeouts

## 2.1 Design

> **Run on: VM 230**

⟦C2⟧

Timeouts are handled as follows.

| Current state | After the deadline passes | Reason |
|---|---|---|
| `claimed` | `timed_out` | execution had not started, so no external processing was done |
| `executing` | `recovery_required` | it is not judged to have stopped |
| `cancel_requested` | `recovery_required` | the stop has not been confirmed |

`recovery_required` is not automatically changed to `failed` or `cancelled`. Judgments and transitions are kept in the audit log, and times are compared in UTC. The table has no dedicated deadline column, so `claimed_at`, `started_at` and a timeout in seconds passed as a function argument are used, and the DB schema is not changed.

## 2.2 Building and Testing It

> **Run on: VM 230**

⟦C3⟧

11 timeout transition tests passed and just 1 failed. The implementation processes in order of `claimed_at`, so the order of the audit log differed from the registration order the test assumed. The order of the records itself is not a problem, so we fix the test to check the content of the recorded operations rather than their order.

> **Run on: VM 230**

⟦C4⟧

| Item | Result |
|---|---|
| Timeout and recovery tests | 12 passed |
| All tests | **166 passed** |

We also checked the audit log, prevention of double execution, comparison in UTC, and transaction rollback on errors.

> **Caution:** What was built here is only the function that finds expired executions. The timer that runs it on a schedule is built in Part 83.

# Chapter 3: Resolving Recovery

## 3.1 Design

> **Run on: VM 230**

⟦C5⟧

The current recovery processing had no way to record "who checked what, and why they judged recovery complete". We set the following conditions.

1. Only executions in `recovery_required` can be resolved
2. Record the ID of the person in charge of recovery, separate from the original executor (an ID identical to the original executor is rejected)
3. Make the recovery reason mandatory, and reject empty or overly long input
4. Require an explicit confirmation that the state of the external operation has been checked
5. Limit the resolution to one of `succeeded`, `failed` or `cancelled`
6. Keep the resolution in the audit log (`audit_logs.reason`) and reject double resolutions

## 3.2 Building and Testing It

> **Run on: VM 230**

⟦C6⟧

| Item | Result |
|---|---|
| Syntax check | passed |
| Recovery resolution tests | 10 passed |
| All tests | **176 passed** |
| DB rollback, rejection of double resolution, recording of the reason and person in charge | passed |

> **Caution:** Merely passing the ID of the person in charge to a service function does not authenticate who they are. The mechanism that determines the person in charge from a token with the `recovery` scope in the API is built in Part 81.

# Closing Notes

In Part 80 we built the processing for cancelling, timing out and recovering executions.

| Processing | Transitions |
|---|---|
| Cancellation | `claimed → cancelled`, `executing → cancel_requested → cancelled` |
| Timeout | `claimed → timed_out`, `executing` and `cancel_requested → recovery_required` |
| Resolving recovery | `recovery_required → succeeded`, `failed` or `cancelled` (a different person in charge, a reason and a confirmation are required) |
| Tests | all 176 passed |

In the next part, Part 81, we build the recovery API and tokens with the `recovery` scope.
