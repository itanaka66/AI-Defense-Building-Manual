---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 2"
subtitle: "Part 31: Why the Collector Cannot Read After Log Switching, and the Fix"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 31 of Volume 2 of the "AI Autonomous Cyber Defense System Build Manual". At the end of Part 30, after checking how the Collector reads, we began to investigate how Wazuh's alert logs are switched (rotated). Continuing from there, this part does the following.

1. Find out, using reads only, when and how Wazuh's alert logs are switched
2. Find out why, after the switch on November 21, the Collector could not open the new file and kept reporting `PermissionError`
3. Add a **Default ACL** (an ACL inherited by newly created files and directories) to the per-date directories (`2026`, `2026/Nov`)
4. Test with temporary files that the ACL is inherited, and record the state before an actual switch

The cause turned out to be as follows.

- Alert files are created per date, such as `alerts/2026/Nov/ossec-alerts-21.json`, and `alerts.json` is a hard link to that file (the same inode)
- `/var/ossec/logs/alerts` had a Default ACL, but `2026` and `2026/Nov` below it did not
- So when the date changed and a new file was created, the Collector's user (`wazuh-collector`) was not given read permission on it

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 220**: security-core (root)
  - **postgresql**: LXC 109 (192.168.0.151), OS user `postgres`
- Unless otherwise noted, times are in UTC (Japan time is 9 hours ahead).

# Chapter 1: Finding Out How the Logs Are Switched

## 1.1 The logrotate Settings

> **Run on: VM 220**

Look for settings for Wazuh's alert logs in the OS logrotate.

⟦C0⟧

There was no setting in `/etc/logrotate.d` targeting `alerts.json`, and no `copytruncate` (truncating the file in place) setting either. The alert logs are switched by Wazuh itself, not by the OS logrotate.

## 1.2 The List of Alert Files

⟦C1⟧

Directly under `alerts` there were only `alerts.log` (inode 5409380) and `alerts.json` (inode 5409517). Look again including subdirectories.

⟦C2⟧

This showed the following.

- The logs for the 17th to the 20th are compressed, such as `2026/Nov/ossec-alerts-17.json.gz` (with a `.sum` file as well)
- `alerts.json` and `2026/Nov/ossec-alerts-21.json` have the same inode (5409517); they are hard links

Old logs that have been switched out do not remain as ordinary `.json` files.

## 1.3 What the Collector Does When the Old Inode Is Not Found

⟦C3⟧

When the saved inode differs from the current file, `open_initial_file()` looks for the old inode among uncompressed `.json` files and, if found, resumes from the saved position. If not found, it raises an exception and stops; **it does not silently skip to the end of the current file**. It is designed on the safe side, so that no data is skipped.

## 1.4 Wazuh's Switching Settings

⟦C4⟧

| Setting | Value | Meaning |
|---|---|---|
| `monitord.day_wait` | 10 | Wait 10 seconds before switching, compressing and signing |
| `monitord.compress` | 1 | Compress |
| `monitord.sign` | 1 | Sign |
| `monitord.rotate_log` | 1 | Switch the plain and JSON logs daily |

Look at the switching records in the log.

⟦C5⟧

⟦C6⟧

The switch took place at 00:00:10 on November 21.

# Chapter 2: Why the Collector Could Not Read After the Switch

## 2.1 The Collector's Log Around the Switch

⟦C7⟧

From 00:14:24 to 00:14:59 the following error appeared every second.

⟦C8⟧

The Collector could not open the file newly created by the switch.

## 2.2 Checking the ACL

⟦C9⟧

`/var/ossec/logs/alerts` has a Default ACL (`default:user:wazuh-collector:r-x` and so on), and the current files (`alerts.json` and `ossec-alerts-21.json`) have `user:wazuh-collector:r--` (added in Part 29). However, the per-date files are created inside `2026/Nov`.

⟦C10⟧

`2026` and `2026/Nov` had an ordinary ACL (`user:wazuh-collector:r-x`), but **no Default ACL**. So files newly created inside `2026/Nov` do not inherit the Collector's read permission.

## 2.3 The Process That Creates the Files

⟦C11⟧

`wazuh-analysisd` (PID 1701) and `wazuh-monitord` (PID 1873) both ran as the `wazuh` user. See which of them has the files open.

⟦C12⟧

`wazuh-analysisd` had `ossec-alerts-21.json` and `ossec-alerts-21.log` open for writing. The JSON alert file is created by `wazuh-analysisd`. Look at that process's umask.

⟦C13⟧

⟦C14⟧

⟦C15⟧

The files were `0640` (`-rw-r-----`) and owned by `wazuh:wazuh`. The umask alone does not give `wazuh-collector` read permission.

# Chapter 3: Adding a Default ACL

Add the following Default ACL to `2026` and `2026/Nov`. The ordinary ACL is not changed; we only add inheritance for newly created items. No Wazuh restart is needed.

| Who | Permission to inherit |
|---|---|
| Owner | `rwx` |
| `wazuh-collector` | `r-x` (read and traverse only; no write) |
| Group | `r-x` |
| Others | None |

Because files are created as `0640`, the mask makes `wazuh-collector`'s effective permission `r--`.

> **Run on: VM 220**

⟦C16⟧

It finishes without output. Check it.

⟦C17⟧

Both directories kept their ordinary ACL and gained the following Default ACL.

⟦C18⟧

Check that the Collector is running and can read the current file.

⟦C19⟧

`active` and `ALERT_READABLE=0` were shown.

# Chapter 4: Recording the State Before the Switch

## 4.1 Time and Files

⟦C20⟧

The time is UTC and synchronized with NTP; `alerts.json` and the per-date file had the same inode (5409517) and were 883,525 bytes.

## 4.2 The Collector's Read Position

Show only the inode and the position (offset) from the state file and compare them with the current file.

⟦C21⟧

⟦C22⟧

The Collector had read to the end of the file.

## 4.3 Service and Storage Status

⟦C23⟧

There were no matching log lines (this is not abnormal; the Collector does not log simply because it saved new alerts).

⟦C24⟧

`ActiveState=active`, `SubState=running`, `NRestarts=0` and `ExecMainStatus=0`.

> **Run on: postgresql** (OS user `postgres`; you are already logged in as `postgres`, so `sudo` is not used)

⟦C25⟧

In the last 15 minutes, 4 events (4 distinct `event_id`s) had been saved.

# Chapter 5: Testing That the ACL Is Inherited

## 5.1 A New File

As the `wazuh` user, create a temporary file with `0640`, the same as real log files, and test whether the Collector's user can read it. Delete it after the test.

> **Caution**: The commands below avoid `exit` and `set -e`. Commands that end the shell can close the console. Also, `mktemp` creates files as `0600`, which makes the mask `---` and the file unreadable. Always `chmod 640` before testing.

> **Run on: VM 220**

⟦C26⟧

⟦C27⟧

The ACL was inherited, the effective permission was `r--`, and the Collector's user could read the file.

## 5.2 A New Month Directory

In December, `2026/Dec` will be created. Create a temporary directory inside `2026` and test whether inheritance reaches the files inside it.

⟦C28⟧

`COLLECTOR_READ_TEST_EXIT=0` and `TEST_DIRECTORY_REMOVED` were shown. Files inside a new month directory can also be read by the Collector's user.

# Chapter 6: Checks Before Waiting for the Switch

## 6.1 Wazuh's Records and Processes

⟦C29⟧

The only switching record was the one at 00:00:10 on November 21.

⟦C30⟧

The only process with the JSON file open was still `wazuh-analysisd` (PID 1701). Record the ACL of the current file to compare it after the switch.

⟦C31⟧

⟦C32⟧

## 6.2 Wazuh's Version and Settings

⟦C33⟧

Wazuh was v4.14.10, and `wazuh-analysisd` had started at 09:17:10 on November 21, 2026.

⟦C34⟧

| Setting | Value |
|---|---|
| `jsonout_output` | `yes` (output JSON alerts) |
| `alerts_log` | `yes` |
| `logall` / `logall_json` | `no` (not saving every event) |
| `log_alert_level` | 3 (record level 3 and above) |

⟦C35⟧

`alerts` also has a Default ACL. Now `alerts` → `2026` → `Nov` all have a Default ACL, so future year and month directories will inherit it too.

## 6.3 The Baseline Just Before the Switch

⟦C36⟧

Inode 5409517; the size and the position were both 9,471,550 bytes, and nothing was left unread.

⟦C37⟧

`ossec-alerts-22.json` had not been created yet. All previous switches happened around 00:00:10, so the next is expected around 00:00:10 on November 22 (09:00:10 Japan time). After the switch (09:05 Japan time or later), check with the following command.

⟦C38⟧

Do not trigger a switch by hand or restart Wazuh; wait for the normal switch.

# Closing Notes

In Part 31 we found why the Collector could not read the new file after log switching, and fixed it.

| Item | Result |
|---|---|
| How logs are switched | Wazuh (`wazuh-monitord`) switches daily around 00:00:10 and compresses old logs to `.json.gz` |
| `alerts.json` | A hard link to the per-date file (`2026/Nov/ossec-alerts-DD.json`) |
| Why it stopped | `2026` and `2026/Nov` had no Default ACL, so new files did not get the Collector's read permission |
| Fix | Added a Default ACL to `2026` and `2026/Nov` (Collector `r-x`, no write) |
| Tests | Both a new file and a new month directory were readable by the Collector's user |
| Before the switch | Nothing unread, `NRestarts=0`, saving to PostgreSQL continuing |

In Part 32 we confirm that the Collector read the new file after an actual switch, and recover events that were not saved in the past.
