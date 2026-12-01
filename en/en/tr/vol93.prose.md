---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 93: Daily DB Backups"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 93 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 92 we ran the notification worker in production. Here we first examine the notification operations, then build a mechanism to back up the AI Defense Manager's SQLite DB every day (Part 84 found that there were no DB backups).

| Item | Setting |
|---|---|
| Method | Python's `sqlite3.Connection.backup()` (SQLite online backup) |
| Run time | every day at 02:15 (Japan time) |
| Destination | `/var/backups/ai-defense-manager/daily/` |
| Permissions | root only (directory `700`, files `600`) |
| Verification | `integrity_check` and a check of the required tables after the backup |
| Generations | keep 14 days |
| Run management | a dedicated systemd service and timer |

The production DB is opened read-only and its contents are not changed. FSS, monitoring and the notification worker are not touched.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Examining the Notification Operations

> **Run on: VM 230**

⟦C0⟧

| Item | Result |
|---|---|
| Scheduled worker runs | all 4 checked were `status=ok` |
| Send failures and unconfirmed | 0 |
| Outbox | 2 sent, 0 unprocessed |
| Dead Letter | 0 |
| SQLite | `integrity_check = ok` |

# Chapter 2: The Current State of Backups

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

The FSS verification timer is running, but it is separate from backups of the AI Defense Manager's SQLite DB. No backup script or dedicated timer was found, and the DB backups that remained all dated from before 04:39 on November 27, 2026 (90,112 bytes).

> **Run on: VM 230**

⟦C3⟧

| Item | Current DB | Backup from 04:39 on November 27 |
|---|---|---|
| Number of tables | 11 | 7 |
| Size | 192,512 bytes | 90,112 bytes |
| `integrity_check` | `ok` | — |

`dependency_monitor_history`, `dependency_monitor_state`, `execution_records` and `notification_outbox`, which are in the current DB, are not in the earlier backup. The earlier backup is not enough to restore the current DB. There is about 39 GB free. The DB is in WAL mode, so rather than copying the file as is, we use SQLite's backup API.

# Chapter 3: Building the Backup

## 3.1 The Script, Service and Timer

The backup is created in a temporary file, and only one that passes the integrity check is saved for real. The timer is enabled only after the first backup succeeds (the script uses `set -e`, so if the first backup fails it does not proceed to enabling the timer).

> **Run on: VM 230**

⟦C4⟧

Unit verification succeeded, but the first backup failed.

> **Run on: VM 230**

⟦C5⟧

## 3.2 Adding Permissions

The service runs as root, but `CapabilityBoundingSet=` had removed even root's permission to read files, so it could not get through the DB directory with permissions `750`. The DB is not corrupted. We allow only `CAP_DAC_READ_SEARCH`, which is needed for reading.

> **Run on: VM 230**

⟦C6⟧

> **Run on: VM 230**

⟦C7⟧

It still failed. SQLite is in WAL mode and needs to create a shared-memory file (`-shm`) even when opening read-only, but `ReadOnlyPaths` forbade writes to the DB directory. Keeping the connection to the DB file itself read-only, we fix only the service's directory restriction.

> **Run on: VM 230**

⟦C8⟧

> **Run on: VM 230**

⟦C9⟧

It still failed. The service has only `CAP_DAC_READ_SEARCH` and is not the owner of the DB directory, so it cannot complete the shared-memory operation. We also add `CAP_DAC_OVERRIDE`. The restriction of the access scope by `ProtectSystem=strict` and `ReadWritePaths` is kept, and the DB file itself is still opened with `mode=ro`.

> **Run on: VM 230**

⟦C10⟧

The first backup, `ai-defense-20261127T201901Z.db` (192,512 bytes), was created and passed the script's integrity check and the check of the required tables.

## 3.3 Owners of the WAL and SHM Files

> **Run on: VM 230**

⟦C11⟧

The backup had `integrity_check=ok`, 11 tables, and all 4 required tables. However, during the backup, root-owned `ai-defense.db-shm` and `ai-defense.db-wal` had been created in the DB directory, and the SHM in particular was `root:root 600`. The service user `ai-defense` might become unable to use them.

> **Run on: VM 230**

⟦C12⟧

The ACL tools (`setfacl`, `getfacl`) were not installed. Without adding packages, and keeping the backup destination at `root:root`, `700`, we add processing that returns the owner of the WAL and SHM to `ai-defense` after closing the SQLite connection.

> **Run on: VM 230**

⟦C13⟧

> **Run on: VM 230**

⟦C14⟧

> **Run on: VM 230**

⟦C15⟧

The three files, the DB itself, the WAL and the SHM, were returned to `ai-defense:ai-defense`, `600`, but the backup with the fixed script failed.

⟦C16⟧

systemd's `CapabilityBoundingSet` lacked `CAP_CHOWN`, so the owner could not be changed back. We add only `CAP_CHOWN`.

> **Run on: VM 230**

⟦C17⟧

The backup succeeded (192,512 bytes); the DB itself, the WAL and the SHM were all `ai-defense:ai-defense`, `600`, and the destination remained `root:root`, `700`.

## 3.4 Checking, Then Enabling the Timer

> **Run on: VM 230**

⟦C18⟧

| Item | Result |
|---|---|
| First backup | `ai-defense-20261127T202430Z.db` (192,512 bytes) |
| Integrity | `integrity_check=ok`, 11 tables, all required tables present |
| Permissions | destination `root:root`, `700`; files `root:root`, `600` |
| Timer | `enabled`, `active`, every day at 02:15 (Japan time) |

# Closing Notes

In Part 93 we built daily backups of the AI Defense Manager DB.

| Item | Result |
|---|---|
| Notification operations | the worker is normal; 0 failures and 0 Dead Letters |
| Method | SQLite online backup; only backups that pass verification are kept |
| Permissions | only `CAP_DAC_READ_SEARCH`, `CAP_DAC_OVERRIDE` and `CAP_CHOWN` are allowed |
| WAL and SHM | the owner is returned to `ai-defense` after the backup |
| Timer | every day at 02:15, keeping 14 days |

In the next part, Part 94, we build the fifth agent, "SecurityReportAgent".
