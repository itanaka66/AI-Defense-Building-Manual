---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 82: Auditing Token Issuance and Revocation, and Testing the CLI"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 82 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 81 we built the `recovery` scope and the recovery API. Before issuing a token just for recovery, we check and strengthen token management itself.

1. Keep token issuance and revocation in the audit log in the same transaction
2. Do a final review of the whole token mechanism
3. Check with tests how the token-issuing CLI is built for safety

There are no changes to the production DB, no token issuance and no service restart.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Keeping Issuance and Revocation in the Audit Log

## 1.1 Current Token Management

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

| Item checked | Result |
|---|---|
| Issuing a token with only the `recovery` scope | possible |
| Separation of `approve` and `recovery` | in place |
| Validity (1–365 days) and revocation | in place |
| Displaying and storing the secret value | not shown on screen; only the hash in the DB |
| **Audit log of issuance and revocation** | **not kept** |

## 1.2 Design

1. Make token issuance and recording in the audit log a single DB transaction
2. Make revocation and recording in the audit log a single transaction too
3. Record issuance as `api_token_issued` and revocation as `api_token_revoked`
4. Keep no secret values or hashes in the audit log
5. If the audit log cannot be written, roll back the issuance or revocation as well
6. Record the operator as the root that ran the CLI, like `uid:0`, so that it is not confused with API token IDs

## 1.3 Implementing It

Three files change: `app/services/api_tokens.py`, `app/cli/api_tokens.py` and `tests/test_api_tokens.py`.

> **Run on: VM 230**

⟦C2⟧

The 15 token tests and all 193 tests passed, and we also confirmed that issuance is rolled back when the audit log cannot be written.

## 1.4 Reviewing It

> **Run on: VM 230**

⟦C3⟧

> **Run on: VM 230**

⟦C4⟧

`git diff` could not be used because this directory is not a Git repository. The review found two things to fix.

1. In `issue_token()`, validation of the operator (`actor`) is not called; use the same `_validate_actor()` as `revoke_token()`
2. The token audit INSERT uses the `reason` column, but the basic schema of `audit_logs` has no such column (it was added in Part 77); like the existing audit log writes, use only the five basic columns

## 1.5 Fixing It

> **Run on: VM 230**

⟦C5⟧

Although the `reason` column was removed from the test `audit_logs`, the SQL in the existing test `test_issue_writes_audit_without_secret` still read `reason`. It was not the service implementation but the test SQL that was out of date.

> **Run on: VM 230**

⟦C6⟧

> **Run on: VM 230**

⟦C7⟧

| Item | Result |
|---|---|
| API token tests | 16 passed |
| All tests | **194 passed** |
| Validating `actor` at issuance, rolling back issuance when the audit log fails, recording the revocation audit | passed |

# Chapter 2: A Final Review of the Token Mechanism

> **Run on: VM 230**

⟦C8⟧

> **Run on: VM 230**

⟦C9⟧

| Item | Judgment | Details |
|---|---|---|
| Scope separation | good | `read`, `analyze`, `approve` and `recovery` are separated per route |
| Token storage | good | only SHA-256 hashes in the DB |
| Authentication | good | checks revocation, expiry and scope |
| Audit log | good | records issuance and revocation |
| CLI display of secrets | good | the token value is not printed to standard output |
| CLI file protection | good | `O_NOFOLLOW`, `O_EXCL`, `0600`, `fsync` |
| CLI tests | insufficient | there are no tests dedicated to the CLI |

# Chapter 3: CLI Tests

## 3.1 How the Current Tests Are Built

> **Run on: VM 230**

⟦C10⟧

There were 16 token lifecycle tests, and for the CLI only the help text was checked. We leave the existing `tests/test_api_tokens.py` unchanged and add a new `tests/test_api_token_cli.py`. It uses stand-ins and neither issues real tokens nor connects to the production DB.

## 3.2 Adding Tests

> **Run on: VM 230**

⟦C11⟧

All 8 added tests passed.

- Reject running as anyone other than root
- Reject overwriting an existing file
- Reject symbolic links (to files and directories)
- Reject inappropriate directory permissions
- Create the file owned by root with `0600`
- When writing fails, revoke the issued token
- Do not print secrets to standard output

## 3.3 All Tests

> **Run on: VM 230**

⟦C12⟧

All 202 passed, and the service remains `active` with `NRestarts=0`.

# Closing Notes

In Part 82 we strengthened token management.

| Item | Result |
|---|---|
| Auditing issuance and revocation | `api_token_issued` and `api_token_revoked` are recorded in the same transaction; rolled back on failure |
| Operator | the CLI records `uid:0` and the like |
| CLI tests | 8 passed |
| Tests | all 202 passed |

In the next part, Part 83, we run the timeout detection built in Part 80 on a schedule with a systemd timer.
