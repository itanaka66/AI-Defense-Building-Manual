---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 92: Running the Notification Worker in Production"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 92 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 91 we made the 5-minute monitoring register into the notification Outbox. Here we check the notification worker and then run it in production.

1. Run the worker once by hand with SMTP still disabled
2. On a temporary DB, check the normal flow through the CLI, send failures and the Dead Letter, and lease expiry
3. Enable SMTP, and create the worker's systemd service and timer (every minute)
4. Actually send one failure email and one recovery email, confirm that they arrived, then start the timer

The existing 5-minute monitoring (Dependency Monitor) is not changed.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Running the Worker with SMTP Disabled

As the `ai-defense` user, with `/etc/ai-defense-manager/smtp.env` loaded only into the worker process, we run it just once. Since it is still `AIDM_SMTP_ENABLED=false`, no mail is sent and the Outbox is not updated.

> **Run on: VM 230**

⟦C0⟧

The SMTP settings file could be read, SMTP was `false`, and the worker returned `disabled` with exit status `0`.

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

When `smtp_enabled=False`, it returns `disabled` before opening the DB. When sending succeeds, it calls `mark_notification_sent()`; when it fails, `mark_notification_failed()`.

> **Run on: VM 230**

⟦C3⟧

The 15 tests for the worker, the Outbox and the link with failure detection passed.

# Chapter 2: Checking on a Temporary DB

## 2.1 The Normal Flow

> **Run on: VM 230**

⟦C4⟧

SMTP is disabled, the production DB is `ai-defense:ai-defense`, `600`, and the worker's systemd service and timer do not exist yet. We create a temporary DB under `/tmp`, replace the sending function with a test version, and run the CLI itself.

> **Run on: VM 230**

⟦C5⟧

| Item checked | Result |
|---|---|
| Registering a failure event | succeeded |
| Worker pick-up | 1 |
| Calls to the sending function (replaced) | 1 |
| Outbox state | `sent` (`attempts` 1, `last_error` NULL) |
| Lease token | released |
| SQLite integrity | `ok` |

## 2.2 Send Failures and the Dead Letter

> **Run on: VM 230**

⟦C6⟧

| Attempt | Result | Outbox state |
|---:|---|---|
| 1–4 | failed | `pending` |
| 5 | failed | `dead_letter` |

With `attempts=5`, the lease token was released each time, and the only error recorded was `smtp_runtimeerror`. Secrets such as the body of the SMTP response are not recorded.

## 2.3 Lease Expiry

Assuming the worker stopped partway through processing, we check whether another worker can re-claim the event after the lease expires.

> **Run on: VM 230**

⟦C7⟧

| Item checked | Result |
|---|---|
| Pick-up by worker A | succeeded |
| Re-claim by worker B before expiry | rejected |
| Re-claim by worker B after expiry | succeeded (the token changes) |
| "Sent" update with the old token | `False` (rejected) |
| "Sent" update with the new token | `True` |
| Final state | `sent`, `attempts=2` |

## 2.4 Checking Production and the Full Test Suite

> **Run on: VM 230**

⟦C8⟧

> **Run on: VM 230**

⟦C9⟧

The worker's service and timer did not exist yet, the monitoring timer was `enabled / active`, the Outbox table existed with 0 rows, and SQLite integrity was `ok`. All 258 tests passed.

# Chapter 3: Running It in Production

## 3.1 Final Checks

> **Run on: VM 230**

⟦C10⟧

The SMTP credentials are set, and the `ai-defense` user can read the environment file.

## 3.2 Enabling SMTP and Creating the Service and Timer

We enable SMTP and create a dedicated systemd service (oneshot) and timer (every minute). So that notifications that had accumulated before the test are not sent unexpectedly, **the timer is only registered and enabled, and not started yet**.

> **Run on: VM 230**

⟦C11⟧

SMTP is enabled, the worker service is registered, and the timer is `enabled / inactive`. There were 0 events waiting to be sent.

## 3.3 Sending a Failure Email

We register just one test "Ollama failure" event in the production Outbox and run the worker once through systemd. The recipient is the configured `test@gmail.com`.

> **Run on: VM 230**

⟦C12⟧

The worker reported `success`, picked up and sent 1, the Outbox became `sent`, the lease token was released, and SQLite integrity was `ok`. In the original build, we confirmed that an email with the subject `[AI Defense Manager] 障害発生: ollama` (failure: ollama) arrived and that its body stated `up → down` for `ollama`.

## 3.4 Sending a Recovery Email

> **Run on: VM 230**

⟦C13⟧

| Item | Failure notification | Recovery notification |
|---|---|---|
| Event | `up → down` | `down → up` |
| Outbox ID | 1 | 2 |
| SMTP sending | succeeded | succeeded |
| Attempts | 1 | 1 |
| Final state | `sent` | `sent` |

In the original build, we confirmed that the recovery email arrived as well.

## 3.5 Starting the Timer

> **Run on: VM 230**

⟦C14⟧

> **Run on: VM 230**

⟦C15⟧

When checked, the worker was still `activating` (the oneshot service was processing), so we checked the result after it finished. The result of the first scheduled run was as follows, because there was nothing to send.

⟦C16⟧

| Item | State |
|---|---|
| SMTP | enabled |
| Worker service | ended normally (exit status `0`) |
| Worker timer | `enabled / active`, every minute |
| Events waiting to be sent | 0 |
| Events sent | 2 |
| Monitoring timer | `active` |

# Closing Notes

In Part 92 we ran the notification worker in production.

| Part | Behavior |
|---|---|
| Monitoring (Dependency Monitor) | monitors the services it depends on every 5 minutes |
| Outbox | keeps failure and recovery events |
| Notification worker | processes unsent events every minute |
| SMTP | sends to the upstream relay through Postfix |
| On failure | retries, up to 5 times, then the Dead Letter |
| Leases | re-claimed if a worker stops; updates from an old worker are rejected |

In the next part, Part 93, as an operational check we examine the notification worker and the Outbox, and create backups of the AI Defense Manager DB.
