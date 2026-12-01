---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 83: Watching for Execution Timeouts on a Schedule"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 83 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 80 we built the function that finds timed-out executions (`expire_stale_executions_from_database()`). Here we run it on a schedule with a systemd timer.

| Item | Setting |
|---|---|
| Timeout for reserved (`claimed`) | `timed_out` after 300 seconds |
| Timeout for running (`executing`) | `recovery_required` after 600 seconds |
| Watch interval | 60 seconds (the first run 2 minutes after boot) |
| User | `ai-defense` |
| Method | an independent systemd oneshot service and timer |

The existing `ai-defense-manager.service` is not changed or restarted. No external defensive actions are taken and recovery is not finalized automatically.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Reviewing the Execution Gateway

## 1.1 How Cancellation, Recovery and Timeouts Work

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

The design was in order: a cancellation request during execution stays at `cancel_requested` without being mistaken for a completed stop, timeouts while running or while cancellation is requested become `recovery_required`, and `recovery_required` is not finalized automatically. On the other hand, **there was no mechanism to call the timeout-finding function on a schedule**.

## 1.2 The Person in Charge in the Recovery API

> **Run on: VM 230**

⟦C2⟧

In the recovery API, `require_scope("recovery")` first checks authentication and scope, and the token ID is taken from the same Authorization header as the person in charge. It does not take the person in charge from the request body, so there was no problem.

# Chapter 2: Deciding How to Watch

## 2.1 The Current systemd Units and Timers

> **Run on: VM 230**

⟦C3⟧

> **Run on: VM 230**

⟦C4⟧

There is already `ai-defense-fss-verify.timer` (Part 66), so watching with an independent systemd timer fits how this VM is operated.

## 2.2 Whether the Service User Can Use the DB

> **Run on: VM 230**

⟦C5⟧

The DB directory is `ai-defense:ai-defense` and the DB file is `0600`, so the `ai-defense` user can read and write them. systemd is 255 and can use oneshot services and timers.

# Chapter 3: Building the Watch CLI

## 3.1 How the Existing CLIs and Tests Are Built

> **Run on: VM 230**

⟦C6⟧

> **Run on: VM 230**

⟦C7⟧

The existing CLIs use `argparse` and `unittest`, and `expire_stale_executions_from_database()` for the production DB already exists. The timeout function returns lists of the IDs of executions moved to `timed_out` and `recovery_required`, so the CLI shows no IDs or DB contents, only the counts moved. The tests replace the DB function with a stand-in, cutting off the path to the production DB itself.

## 3.2 Building and Testing It

We create only two files: the new `app/cli/execution_timeout_monitor.py` and `tests/test_execution_timeout_monitor.py`.

> **Run on: VM 230**

⟦C8⟧

1 test failed. The return value was checked in the wrong order: `result["recovery_required"]` was read first, so when the key was missing it raised `KeyError` instead of the expected `TypeError`. We fix it to check first that the return value is a dictionary and has the required keys.

> **Run on: VM 230**

⟦C9⟧

All 5 watch CLI tests passed (input validation, the 300- and 600-second settings, printing only counts, and not printing information on errors).

> **Run on: VM 230**

⟦C10⟧

All 207 passed.

# Chapter 4: Running It with a Timer

## 4.1 Creating the Service and Timer

We create two files, `ai-defense-execution-timeout.service` (oneshot) and `ai-defense-execution-timeout.timer`, and check them statically. At this stage the timer is not enabled and `daemon-reload` is not run.

> **Run on: VM 230**

⟦C11⟧

Creating the two files and the static check passed, and the timer remains `disabled` and `inactive`.

## 4.2 Checking as the Service User

> **Run on: VM 230**

⟦C12⟧

| Item | Result |
|---|---|
| Importing the CLI as `ai-defense` | succeeded |
| Timeout settings | 300 and 600 seconds |
| Reading the DB, writing to the DB directory | possible |
| systemd security assessment | Exposure 4.3 (OK) |

## 4.3 Enabling the Timer

Once the timer is enabled, the watch CLI checks the production DB on a schedule, and if any execution has passed its deadline, moves its state and keeps an audit log. The first watch may run right away at startup.

> **Run on: VM 230**

⟦C13⟧

> **Run on: VM 230**

⟦C14⟧

> **Run on: VM 230**

⟦C15⟧

| Item checked | Result |
|---|---|
| Timer | `active`, `enabled`, every 60 seconds |
| Watch service | `Result=success`, exit code `0` |
| Result of the first watch | 0 `timed_out`, 0 `recovery_required` |
| API service | `active (running)`, PID 62629, 0 restarts |

# Closing Notes

In Part 83 we made execution timeouts be watched automatically every 60 seconds.

| Item | Result |
|---|---|
| Watch CLI | `app/cli/execution_timeout_monitor.py` (prints only counts) |
| systemd | `ai-defense-execution-timeout.service` and `.timer` (every 60 seconds as `ai-defense`) |
| Tests | all 207 passed |
| First watch | 0 executions moved |

In the next part, Part 84, we investigate the FSS verification failures found while checking how DB migrations are built and the backups.
