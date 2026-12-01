---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 88: The Notification Outbox"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 88 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 87 it became possible to detect monitoring failures (`down`) and recoveries (`up`). Here we build the foundation for notifying them.

Notifications are not sent on the spot. They are first registered in the DB's "Outbox" (a place for notifications waiting to be sent), and a separate worker picks them up and sends them.

| Decision | Details |
|---|---|
| Notification events | `dependency_down` and `dependency_up`, only when the state changes |
| Registration | the state update, history and audit log, and registration in the Outbox, are done in the same transaction |
| Double registration | prevented by a unique event key |
| Sending | split off into a separate worker; on failure, retry at increasing intervals (exponential backoff), with an upper limit |
| Mutual exclusion when picking up | a lease (the right for a fixed time after picking up) and a lease token that changes each time it is picked up |

In this part the tests use only temporary DBs; the production DB, systemd and the API service are not changed.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: The Current Design

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

There was no feature for actually sending notifications. `notify` in `execution_gateway.py` is only registered as a kind of action that can be approved; there is no sending processing, and no settings for notification destinations or webhooks.

> **Run on: VM 230**

⟦C3⟧

> **Run on: VM 230**

⟦C4⟧

> **Run on: VM 230**

⟦C5⟧

`record_dependency_check()` judges state changes, updates the state and records the audit log in the same transaction, and returns the change information. This is the starting point for creating notification events.

# Chapter 2: Building the Outbox

## 2.1 The Outbox Module

We create an independent module, `notification_outbox`, and its tests (this environment has no `pytest`, so we use `unittest`, as the existing tests do).

> **Run on: VM 230**

⟦C6⟧

The 5 basic Outbox tests passed (preventing double registration, picking up what to send, marking as sent, exponential backoff, the retry limit, and re-claiming an expired lease).

## 2.2 Making the State Change and Outbox Registration One

By default, notifications are not registered, so the behavior of the running production timer does not change. Only when notification registration is enabled is the write to the Outbox included in the same transaction.

> **Run on: VM 230**

⟦C7⟧

The rollback test failed. Failure detection is "two consecutive" by default, so a single failure after a success, as in the test, does not change `up → down`, and no INSERT into the Outbox happened. We fix the test to "first failure → the change happens on the second failure".

> **Run on: VM 230**

⟦C8⟧

> **Run on: VM 230**

⟦C9⟧

All 8 passed.

1. Register notification events only on failure and recovery
2. Do the monitoring history, state, audit log and Outbox registration in the same transaction
3. When Outbox registration fails, roll back the state change too

## 2.3 The Full Test Suite

> **Run on: VM 230**

⟦C10⟧

All 244 passed.

# Chapter 3: Rejecting Updates from Old Workers

> **Run on: VM 230**

⟦C11⟧

With the current lease method, even if another worker re-claims an event after the lease expires, the old worker can still later update it to `sent` or `failed`. We issue a different lease token each time an event is picked up, and check that token when updating the result.

> **Run on: VM 230**

⟦C12⟧

All 9 passed. We confirmed that for an event re-claimed after expiry, both `sent` and `failed` updates from the old worker are rejected, and only the new worker can finalize it.

# Closing Notes

In Part 88 we built the notification Outbox.

| Item | Result |
|---|---|
| Outbox | `notification_outbox`: prevents double registration, exponential backoff, retry limit, leases |
| Registration | only on failure and recovery, in the same transaction as the state change (disabled by default) |
| Mutual exclusion | a lease token that changes each time it is picked up rejects updates from old workers |
| Tests | all 244 passed |
| Production | not deployed yet |

In the next part, Part 89, as preparation for sending notifications by email (SMTP), we set up the mail relay server.
