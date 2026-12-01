---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 76: A Mechanism for Approving and Rejecting Action Proposals"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 76 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". Up to Part 75, AI analysis and the defense decision could go as far as creating action proposals awaiting approval (`PENDING`). Here we build a mechanism for a person to approve or reject those proposals.

| Decision | Details |
|---|---|
| State transitions | from `PENDING` to `APPROVED` (approved) or `REJECTED` (rejected), only once; approving or rejecting again from a finished state is not possible |
| Concurrent requests | an SQLite transaction and a conditional UPDATE ensure the state changes only once; the second attempt gets `409 Conflict` |
| Records | the approver (API token ID), the time and the operation are kept in the audit log |
| Scope | approving and rejecting use a new `approve` scope; the `analyze` scope used for analysis cannot approve |
| Defensive actions | even when approved, IP blocking and the like are not executed (execution is a separate step) |

The existing DB tables (`action_proposals`, `action_approvals`, `audit_logs`) are used; no tables are created. The production service is not restarted.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Examining the Current Design

## 1.1 Action Proposals and Approvals

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

| Feature | Current state |
|---|---|
| Saving proposals awaiting approval | implemented |
| Approve and reject API | none |
| Approver and time | the DB has columns for them |
| Rejecting double approvals, preventing double execution after approval | none |
| Audit log | only when an analysis is created |

## 1.2 How Authentication Works

> **Run on: VM 230**

⟦C2⟧

API tokens had only two scopes, `read` and `analyze`. Reusing `analyze` for approval would give tokens meant for analysis the power to approve defensive actions as well. So we create an independent `approve` scope for approval. The following five files change.

| File | Change |
|---|---|
| `app/services/action_approval.py` (new) | approve and reject, mutual exclusion, audit log |
| `app/api/approvals.py` (new) | the approve and reject API |
| `tests/test_action_approval.py` (new) | tests for state transitions, conflicts and double operations |
| `app/services/api_tokens.py` | add the `approve` scope |
| `app/main.py` | register the approval API router |

# Chapter 2: Building Approve and Reject

## 2.1 Creating the Approval Service and API

> **Run on: VM 230**

⟦C3⟧

> **Caution:** In the original build, this script only got as far as creating two files: the approval service (`action_approval.py`) and the API (`approvals.py`). Ubuntu has no command called `python`, so it stopped at the following `python - <<'PY'` (adding the scope and registering the router), and the test file was not created. The rest is done in 2.2.

## 2.2 Applying the Remaining Three

As root, using `python3`, we apply the remaining three files in a way that is safe even if they were partially applied (giving the same result however many times it is run). The tests do not use the production DB; they create only the three needed tables in an in-memory SQLite.

> **Run on: VM 230**

⟦C4⟧

The tests for approve, reject, the audit log and so on passed, but 1 failed. On the test SQLite connection, the transaction had not ended after the first approval, so the second hit `cannot start a transaction within a transaction`. It was a problem on the test side, not in how the approval service prevents double approvals.

## 2.3 Fixing the Test

> **Run on: VM 230**

⟦C5⟧

| Item | Result |
|---|---|
| Approval feature tests | 7 passed |
| All tests | **82 passed** |
| Mutual exclusion of approve and reject, approver and time, audit log, rollback on errors | passed |
| `ai-defense-manager.service` | `active (running)`, not restarted |

# Chapter 3: Approval Tests over HTTP

## 3.1 Adding Tests

With `TestClient` and stand-ins, we check route registration, Bearer authentication, the `approve` scope check, `404` when the target does not exist, and `409` for a double decision. The production DB and real approval records are not used.

> **Run on: VM 230**

⟦C6⟧

> **Run on: VM 230**

⟦C7⟧

The 4 tests for no authentication, invalid token and insufficient permission passed, but the normal case and the `404`, `409`, `500` and `503` cases all became `401`.

## 3.2 Fixing the Test

> **Run on: VM 230**

⟦C8⟧

| Item checked | Result |
|---|---|
| Approval service tests | 7 passed |
| HTTP authentication and scope tests | 4 passed |
| HTTP approve, reject and exception handling | 6 passed |
| **All tests** | **92 passed** |

> **Caution:** The approver in the audit log (`decided_by`) is not a person's name but the API token ID. If tokens are issued separately for each person in charge, you can trace whose credentials were used to approve.

# Chapter 4: Issuing a Token Just for Approval

## 4.1 Checking How Issuance Works

> **Run on: VM 230**

⟦C9⟧

> **Run on: VM 230**

⟦C10⟧

> **Run on: VM 230**

⟦C11⟧

The token management CLI (Parts 57 and 58) can already handle `read`, `analyze` and `approve`. `issue_token()` also accepts the `approve` scope alone, and checks that the validity period is 1–365 days. Only the CLI help text (`read,analyze`) is out of date; issuance itself has no problem.

## 4.2 Issuing It

| Item | Setting |
|---|---|
| Name | `ai-defense-approval-operator` |
| Scope | `approve` only |
| Validity | 90 days |
| Saved to | `/root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt` |

The secret value is not shown on screen; it is saved in a file that only root can read (`0600`).

> **Run on: VM 230**

⟦C12⟧

We confirmed `TOKEN_ISSUED=YES`. Even if the token value is displayed, do not paste it anywhere or give it to anyone.

> **Run on: VM 230**

⟦C13⟧

The file was `root:root`, `0600`, 77 bytes, with `TOKEN_FILE_CHECK=PASS`. No existing tokens were revoked and the service was not restarted.

# Closing Notes

In Part 76 we built a mechanism for approving and rejecting action proposals.

| Item | Result |
|---|---|
| Approval service and API | from `PENDING` to `APPROVED` or `REJECTED` only once; a double decision is `409` |
| Scope | a new `approve` scope (tokens for analysis cannot approve) |
| Audit log | approver (token ID), time and operation |
| Tests | all 92 passed |
| Token just for approval | issued `ai-defense-approval-operator` (`approve`, 90 days) |
| Production service | not restarted (the approval API is not yet in the running process) |

In the next part, Part 77, without stopping production, we check the approval API on a separate port with a temporary DB, and add tests for the token lifecycle and recording of approval reasons.
