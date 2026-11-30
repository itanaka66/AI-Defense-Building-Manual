---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 81: The Recovery API and the recovery Scope"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 81 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 80 we built the processing whereby the person in charge resolves an execution that has become `recovery_required`. Here we make it usable from the API.

| Decision | Details |
|---|---|
| Scope | a new `recovery` scope; the `approve` scope cannot recover |
| Person in charge | not taken from the request body; the token ID from the Authorization header is the person in charge |
| Input | the resolution (`succeeded`, `failed`, `cancelled`), a reason (1–1,000 characters), and confirmation that the external state was checked (`true` only) |
| Defensive actions | recovery only records the person in charge's report that they checked the external state; it does not operate the firewall or check the actual defense state |

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: How Authentication Currently Works

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

Authentication is handled by `require_scope()`, which uses the token ID as the person in charge for the audit.

# Chapter 2: Building the Recovery API

## 2.1 Implementing It

We change four places in the source (the scope in `api_tokens.py`, the registration in `main.py`, the CLI help, and the new `app/api/recovery.py`) and create one test file, `tests/test_recovery_api.py`.

> **Run on: VM 230**

⟦C3⟧

> **Caution:** This script stops at a check partway through (`TOKEN_SCOPE_SOURCE_MISMATCH`) because the CLI help text is still old. The scope, the registration in `main.py`, `app/api/recovery.py` and the test file have been applied, so only the remaining CLI help is fixed in 2.2.

## 2.2 Applying the Rest and Testing

Only the help string in `app/cli/api_tokens.py` changes.

> **Run on: VM 230**

⟦C4⟧

The 14 recovery API tests and the 12 token tests all passed, but in the full run the existing `test_approve_scope_is_registered` failed. This test compared the set of allowed scopes for an exact match with the set from before `recovery` was added. It was not a defect in the approval feature; the test's expected value was simply out of date.

## 2.3 Fixing the Test's Expected Value

Only the expected value in `tests/test_action_approval.py` changes.

> **Run on: VM 230**

⟦C5⟧

| Item | Result |
|---|---|
| Recovery API tests | 14 passed |
| API token tests | 12 passed |
| Test for registration of the approval scope | passed |
| All tests | **190 passed** |

# Chapter 3: Checking in Production

## 3.1 The Production DB

> **Run on: VM 230**

⟦C6⟧

| Item | Result |
|---|---|
| `execution_records` | present; allows 8 states including `recovery_required` |
| Columns | the existing 10 columns as before |
| Foreign key to `action_proposals` | unchanged |
| SQLite `integrity_check` | `ok` |

**The state migration of the production DB had already been applied.** No new change to the DB is needed.

> **Caution:** In the build records, by this point the `ai-defense-manager.service` process had been renewed (the PID had changed from `729` to `62629`). It is thought that the state migration was applied by DB initialization when the service started (the migration built in during Part 79). When and why it was restarted is not in the records (see the Missing Information Memo).

## 3.2 Whether the Running Process Has the Recovery API

> **Run on: VM 230**

⟦C7⟧

> **Run on: VM 230**

⟦C8⟧

The `404` for `/openapi.json` is because of the setting that does not publish OpenAPI (`openapi_url=None`), and is not a problem. In the source we could confirm the registration of the recovery router. So we query the recovery URL with OPTIONS.

> **Run on: VM 230**

⟦C9⟧

`405 Method Not Allowed` with `Allow: POST` came back. This shows that the URL exists and accepts POST. **We confirmed that the running process includes the recovery API.**

# Closing Notes

In Part 81 we built the recovery API and the `recovery` scope.

| Item | Result |
|---|---|
| Recovery API | `/api/v1/recovery/{id}/resolve` (POST, `recovery` scope) |
| Person in charge | the ID of the authenticated token |
| Tests | all 190 passed |
| Production DB | migration to the 8 states already applied |
| Running process | recovery API confirmed (PID 62629) |
| Token just for recovery | not issued yet |

In the next part, Part 82, we make token issuance and revocation be kept in the audit log, and add tests for the token CLI.
