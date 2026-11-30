---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 97: Checking the Report over HTTP in the Shadow Environment"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 97 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 96 we built a shadow environment separated from production (`127.0.0.1:8001`). Here we issue a verification API token only in the shadow DB, and confirm that the fifth agent's report goes into the HTTP response and that token scopes are separated.

| Item | Details |
|---|---|
| Verification token | `analyze` scope only, valid for 1 day, issued only in the shadow DB |
| Plain-text token | not shown on screen or in logs; saved in a file only the `ai-defense` user can read |
| Saving analysis history | replaced with a stand-in in the tests, so nothing is saved to the DB |

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)
- Token IDs are not printed in this book.

# Chapter 1: Checking How Tokens Work

> **Run on: VM 230**

⟦C0⟧

Verification tokens can be issued with `issue_token()`; the plain text is not stored in the DB, only the hash. A token has the form `token_id.secret`, and authentication matches only the secret part after the `.` with SHA-256.

# Chapter 2: Revoking a Token Registered in the Production DB by Mistake

> **Caution:** In the original build, the first verification token was **registered not in the shadow DB but in the production DB**. This was because the Python used for issuing loaded the modules from the production source, not the shadow copy, and used the production DB's `DB_PATH`. The shadow API did not accept that token (the shadow DB had no row for that token ID), and investigating revealed this. When issuing a token, always confirm before issuing that the loaded modules and the DB path belong to the shadow environment (the steps in the next chapter do so).

Although its plain text was not disclosed, the token registered in the production DB by mistake could be used to authenticate to the production API. In the original build, after obtaining approval, only that one token ID was revoked in the production DB (22:31:20 UTC on 2026-11-27; `REVOCATION_UPDATED: True`, and authentication after revocation was `False`). No other tokens, DB rows or the production service were touched. The revocation steps contain the token ID, so they are not printed in this book.

# Chapter 3: Reissuing the Token in the Shadow DB

Before issuing, we confirm that the location of the modules Python loads and the DB path are those of the shadow environment, and stop on the spot if not.

> **Run on: VM 230**

⟦C1⟧

| Item | Result |
|---|---|
| Loaded modules | from the shadow side |
| DB | `/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db` |
| Scope | `analyze` only |
| Token file | UID 999 (`ai-defense`), `0600` |
| Authentication right after issuance | succeeded |

# Chapter 4: Checking the Report over HTTP

## 4.1 The Report HTTP Test

With the new token, we check the shadow API's analysis endpoint. The orchestrator is replaced with a stand-in and history saving is stopped.

> **Run on: VM 230**

⟦C2⟧

| Item checked | Result |
|---|---|
| HTTP status | 200 |
| Report | present (Japanese, severity high, 1 event, policy allowed, `notify`) |
| JSON conversion | passed |
| Orchestrator calls | 1 |
| Calls to the history-saving function | 1 (a stand-in, so nothing is saved to the real DB) |

## 4.2 Token Scope Separation

> **Run on: VM 230**

⟦C3⟧

| Item checked | Result |
|---|---|
| analyze | allowed |
| read, approve, recovery | rejected |
| Invalid token | rejected |
| Undefined scope | rejected |
| DB referred to | the shadow DB |

No privilege escalation occurred.

## 4.3 Audit Records and Consistency in the Shadow DB

In the original build, we also confirmed in the shadow DB that `integrity_check` was `ok`, the verification token was unrevoked and `analyze` only, there was 1 audit log entry for issuing the token (`isolated-test`), and the analysis history remained at 4 (because saving was stopped in the HTTP test).

> **Run on: VM 230**

⟦C4⟧

| Item checked | Result |
|---|---:|
| Foreign key violations | 0 |
| analysis_runs | 4 |
| analysis_evidence | 28 |
| action_proposals | 4 |
| action_approvals | 4 |
| execution_records | 0 |

# Chapter 5: Confirming There Is No Effect on Production

In the original build, we also examined the production DB read-only and confirmed the following.

| Item | Production | Shadow |
|---|---:|---:|
| `integrity_check` | ok | ok |
| Number of tables | 10 | 10 |
| Foreign key violations | 0 | 0 |
| analysis_runs | 4 | 4 |
| analysis_evidence | 28 | 28 |

There are 3 API token rows in production. Revocation is not deletion, so the row of the revoked token remains too. Production has one more audit log entry than the shadow, which is the audit record of the revocation in Chapter 2.

The inventory of production tokens is as follows.

| Token | Scopes | State |
|---|---|---|
| ai-defense-client | analyze / read | valid |
| ai-defense-approval-operator | approve | valid |
| isolated-shadow-analysis-test (the one registered by mistake) | analyze | revoked |

The two existing tokens remain valid, and the production service has not been restarted.

# Closing Notes

In Part 97 we checked the fifth agent's report over HTTP in the shadow environment.

| Item | Result |
|---|---|
| Token registered in production by mistake | revoked (the other tokens remain valid) |
| Verification token | reissued only in the shadow DB (`analyze`, 1 day) |
| HTTP report | 200, with the report JSON |
| Scope separation | only analyze allowed; everything else rejected |
| DB | shadow and production both consistent, no foreign key violations |

In the next part, Part 98, we run HTTP tests through the real orchestrator and audit the differences between the production and shadow sources.
