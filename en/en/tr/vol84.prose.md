---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 84: Checking the DB Migration and the FSS Verification Failures"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 84 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 83 we started watching for execution timeouts. Here we check how the DB migration of execution states is built, and the DB backups. Along the way we found that the FSS (log tampering detection) verification run every 15 minutes since Part 66 was failing, so we investigate the situation.

Everything is done read-only; journals, keys, settings and services are not changed. Key contents are not displayed.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

> **Caution:** Pasting a long check all at once sometimes mixed up the output so that it could not be read. In that case, split the checks into smaller pieces.

# Chapter 1: Checking the DB Migration and Backups

## 1.1 DB Initialization and State Transitions

> **Run on: VM 230**

⟦C0⟧

The main state changes begin with `BEGIN IMMEDIATE`, put the original state in the `WHERE` of the update to detect concurrent updates, and commit the audit log and the state change in the same transaction.

## 1.2 Migration and Backups

> **Run on: VM 230**

⟦C1⟧

| Item checked | Result |
|---|---|
| Migration tests | there are tests for keeping old records, accepting new states, rejecting invalid states, double runs, foreign keys and rollback on failure |
| Backups of the AI Defense Manager DB | **there is no dedicated timer, service or script** (`dpkg-db-backup.timer` is for the OS package DB) |
| Judging whether migration is done | judged by whether the required state strings are contained in the table definition; `PRAGMA user_version` is `0`, and versions are not managed |

For an SQLite DB in WAL mode, copying only the DB file while it is running does not produce a consistent backup. SQLite's online backup feature or the like must be used (it is built in Part 93).

## 1.3 DB Processing at Startup

> **Run on: VM 230**

⟦C2⟧

Each time the API starts, `lifespan()` runs `initialize_database()` → `initialize_api_token_store()` in that order. DB initialization sets up WAL, creates tables and indexes, checks for the addition of `audit_logs.reason`, and migrates execution states.

## 1.4 The FSS Verification Service Is Failing

> **Run on: VM 230**

⟦C3⟧

**`ai-defense-fss-verify.service` was `failed` (exit code `1`).** The timer is running, but the verification itself was failing.

# Chapter 2: Investigating the FSS Verification Failures

## 2.1 What Is Failing

> **Run on: VM 230**

⟦C4⟧

> **Run on: VM 230**

⟦C5⟧

It was not a defect in the verification script; verification of the journals itself was failing (`Tag failed verification`, `File corruption detected`).

> **Run on: VM 230**

⟦C6⟧

| Failed archive | Size | Failure position |
|---|---:|---:|
| `system@1c3b2949...63e4...journal` | 8 MiB | 1,869,760 bytes |
| `system@59f1765e...6a83...journal` | 8 MiB | 1,869,760 bytes |
| `system@cabdbc4d...880f...journal` | 16 MiB | 1,869,760 bytes |

All three are `SEALED` and `SEALED_CONTINUOUS` journals, and they failed at **the same position (the first TAG)**. The verification key was there, with permissions readable only by root. There were no disk I/O or EXT4 errors in the kernel log.

## 2.2 Comparing the Headers

> **Run on: VM 230**

⟦C7⟧

> **Run on: VM 230**

⟦C8⟧

The three failed archives and an archive that passed verification had the same Machine ID, compatibility flags (`SEALED SEALED_CONTINUOUS TAIL_ENTRY_BOOT_ID`) and header size. Since the passing archive verifies with the same verification key, **a mismatch of the verification key as a whole, or sealing being broken across the board, is unlikely**.

## 2.3 Whether the Journals Can Be Read

> **Run on: VM 230**

⟦C9⟧

The last log entries of all three could be read with `journalctl`. However, ordinary reading and FSS verification are separate processes; being readable does not prove that they are cryptographically correct.

# Chapter 3: The Relationship Between the Failed Archives and Boots

## 3.1 The journald Records

> **Run on: VM 230**

⟦C10⟧

> **Run on: VM 230**

⟦C11⟧

At 06:47 UTC and 07:01 UTC on November 24, journald judged the active `system.journal` to be "corrupted or uncleanly shut down", moved it aside and replaced it with a new file. The first archive that fails verification begins right after that.

## 3.2 Boot History

> **Run on: VM 230**

⟦C12⟧

> **Run on: VM 230**

⟦C13⟧

| Boot (UTC) | Last record | Corresponding failed archive |
|---|---|---|
| 11/24 06:47:12 | 06:52:39 | — |
| 11/24 07:01:15 | 07:14:02 | `1c3b...` (07:01–07:14) |
| 11/24 07:20:32 | 20:55:01 | `59f1...` (07:20–20:55) |
| 11/24 21:02:58 | continues until 11/27 | `cabd...` |

On the morning of November 24, VM 230 repeatedly started and stopped within a short time. At the end of the 06:47 boot there is no record of a proper shutdown (`Powering off` and the like).

> **Caution:** When this was compared with the records on the Proxmox side in the original build, the starts and stops of VM 230 accompanied reboots of the Proxmox host (`startall`, `stopall`). The cause of the host reboots is a separate matter from building this defense system, so it is not covered in this book.

# Chapter 4: Whether the Failures Are Fixed in Place

## 4.1 Verification Results So Far

> **Run on: VM 230**

⟦C14⟧

> **Run on: VM 230**

⟦C15⟧

| Target | TAG count | Result |
|---|---:|---|
| `system@a5af...5850...journal` (archive) | 9 | passed |
| `system.journal` (current journal) | 105–110 | passed |
| `system@1c3b...63e4...journal` | 5 | failed |
| `system@59f1...6a83...journal` | 58 | failed |
| `system@cabd...880f...journal` | 135 | failed |

Between 04:18 and 09:09 UTC on November 27, the same three files failed at the same position every time, about every 15 minutes. The passing archive and the current journal passed every time. It is reasonable to see this not as writes still being corrupted, but as **a verification mismatch fixed in those three archives**.

## 4.2 Storage Records

> **Run on: VM 230**

⟦C16⟧

> **Run on: VM 230**

⟦C17⟧

> **Run on: VM 230**

⟦C18⟧

| Item | Result |
|---|---|
| ext4 error records | none |
| Recent kernel I/O errors | none |
| Cumulative I/O error count of the virtual disk (`ioerr_cnt`) | `0x31` (49); when they occurred is unknown, and it did not increase while measured |

There was not enough evidence that a storage fault was the cause.

# Closing Notes

In Part 84 we checked the DB migration and backups, and investigated the FSS verification failures.

| Item | Result |
|---|---|
| DB migration | transactions and tests are in order; there is no version management (`user_version`) |
| DB backups | **none** (built in Part 93) |
| FSS verification | only the three archives created on November 24 keep failing at the first TAG (1,869,760 bytes); the other archive and the current journal pass |
| When the failed archives were made | coincides with the repeated starts and stops in which VM 230 did not shut down properly |
| Cause | not identified (there is also no evidence of a storage fault) |

The three failed archives are left as they are, neither deleted nor repaired (see the Missing Information Memo).

In the next part, Part 85, we review the AI Defense Manager tests and add `/ready`, which reports whether it is ready.
