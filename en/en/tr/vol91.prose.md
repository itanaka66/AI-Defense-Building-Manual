---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 91: Connecting Failure Detection and the Outbox in Production"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 91 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 90 we built the mail sending component and the notification worker, and delivered a test email. Here we do the following.

1. In the sending component, separate the IP address connected to from the host name checked in the certificate
2. On a temporary DB, check the path from registering a notification to marking it sent, as well as retries and the Dead Letter (a place for notifications that could not be sent)
3. Add `--enqueue-notifications` to the monitoring CLI
4. Create the Outbox table in the production DB, and make the 5-minute monitoring register into the Outbox

SMTP stays disabled in this part too (`AIDM_SMTP_ENABLED=false`). The notification worker is not run yet either.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Checking the Current Design

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

> **Run on: VM 230**

⟦C3⟧

The Outbox table has its own initialization function, and registration from the monitoring history defaults to `enqueue_notifications=False`. The current monitoring CLI calls `record_dependency_check()` but does not pass the option for registering into the Outbox, so the 5-minute monitoring only records history and creates no notification events. Notification events are created only on `up → down` and `down → up`, and failure detection is two consecutive failures by default.

> **Run on: VM 230**

⟦C4⟧

# Chapter 2: Separating the Destination and the Certificate Name

## 2.1 The Sending Component

The current `send_notification()` passes the destination IP address to `smtplib.SMTP(host, port)` and also uses that IP address as the name checked in the TLS certificate. But Postfix's certificate is for `smtp-relay.easywrider.com`. We separate the IP address connected to from the name checked in the certificate.

> **Run on: VM 230**

⟦C5⟧

The 6 SMTP TLS tests passed.

## 2.2 Settings and the Worker

> **Run on: VM 230**

⟦C6⟧

> **Run on: VM 230**

⟦C7⟧

> **Run on: VM 230**

⟦C8⟧

We add `smtp_tls_server_name` to `config.py`, pass the certificate name from `notification_worker.py` to the sending component, and add tests.

> **Run on: VM 230**

⟦C9⟧

> **Caution:** In the original build, after this script rewrote the settings and the worker, it stopped because `send.assert_called_once()` appeared in several places in the test file and did not meet the replacement condition (exactly one place). The remaining tests are added in the next step.

> **Run on: VM 230**

⟦C10⟧

The 12 SMTP and worker tests passed.

## 2.3 Fixing the Newlines in the Environment File

The tests passed, but `AIDM_SMTP_TLS_SERVER_NAME` was not in the list of keys in the environment file. Examining the end of the file showed that the characters `\n` had been written as is instead of a newline, so the TLS setting was not read as an independent environment variable. We fix only that part (no password change, no SMTP send, no service restart).

> **Run on: VM 230**

⟦C11⟧

It became `TLS_SERVER_NAME=OK`, and the owner and permissions remained `root:ai-defense`, `640`.

## 2.4 All Tests and Loading

> **Run on: VM 230**

⟦C12⟧

With SMTP still disabled (`False`), the host, port 587, credentials, the TLS name `smtp-relay.easywrider.com` and a 15-second timeout were loaded.

> **Run on: VM 230**

⟦C13⟧

We confirmed that TCP, STARTTLS, certificate and host name matching, TLS 1.3 and SMTP AUTH can all be used (no mail is sent).

# Chapter 3: Checking on a Temporary DB

## 3.1 From Registration to Marking as Sent

Separated from production, we create an SQLite DB in a temporary directory and go through registering a notification event → the worker picking it up → SMTP sending (a stand-in) → marking it sent.

> **Run on: VM 230**

⟦C14⟧

> **Run on: VM 230**

⟦C15⟧

Everything succeeded: the change to an Ollama failure, registration in the Outbox, pick-up by the worker, and marking it sent.

## 3.2 Retries and the Dead Letter

> **Run on: VM 230**

⟦C16⟧

Retries use exponential backoff: 30 seconds after the first failure, 60 after the second, 120 after the third and 240 after the fourth, moving to the Dead Letter on the fifth. To shorten the check, we test with the attempt limit set to 3.

> **Run on: VM 230**

⟦C17⟧

After the first and second failures, it became a retry after 30 and 60 seconds, and on the third it moved to `dead_letter`. The lease token and deadline were released after each failure, and after moving to the Dead Letter it is not picked up.

# Chapter 4: Adding the Notification Option to the Monitoring CLI

## 4.1 The Current Monitoring Service

> **Run on: VM 230**

⟦C18⟧

> **Run on: VM 230**

⟦C19⟧

> **Run on: VM 230**

⟦C20⟧

> **Run on: VM 230**

⟦C21⟧

The monitoring service runs as the `ai-defense` user and can write only to the SQLite data directory. The `ai-defense` user can read the SMTP environment file and can access the production DB and the data directory.

## 4.2 Adding `--enqueue-notifications`

Without changing the default behavior, `record_dependency_check()` is asked to register notifications only when `--enqueue-notifications` is specified.

> **Run on: VM 230**

⟦C22⟧

> **Run on: VM 230**

⟦C23⟧

> **Caution:** In the original build, after this script rewrote the CLI, it stopped because it could not find where to add the tests in the test file. Only the CLI had been rewritten.

> **Run on: VM 230**

⟦C24⟧

The CLI had been rewritten and the syntax check also succeeded, but 1 of 7 tests failed. This was because an existing test expected the old call form (one argument), while the CLI always passed `enqueue_notifications=False`. We fix it to call in the old form when the option is not specified, and to pass the new argument only when it is.

> **Run on: VM 230**

⟦C25⟧

11 tests passed: 8 CLI tests and 3 history integration tests.

## 4.3 Notification-Related Tests

> **Run on: VM 230**

⟦C26⟧

> **Run on: VM 230**

⟦C27⟧

32 passed in total: 21 notification-related and 11 related to the monitoring CLI and history.

# Chapter 5: Creating the Outbox in the Production DB

## 5.1 Prior Checks and a Backup

> **Run on: VM 230**

⟦C28⟧

| Item checked | Result |
|---|---|
| `integrity_check` | `ok` |
| WAL | enabled |
| Existing data | 246 history rows, 3 state rows, 4 audit log entries |
| Outbox table | not yet |
| DB file permissions | `600` |
| Free space in the data area | about 41.4 GB |

> **Run on: VM 230**

⟦C29⟧

We created the backup `/root/ai-defense.db.pre-notification-20261127-193413` and confirmed that the row counts of the three existing tables matched the production DB.

## 5.2 Creating the Table

> **Run on: VM 230**

⟦C30⟧

| Item checked | Result |
|---|---|
| `notification_outbox` | created (15 columns, 0 rows) |
| `idx_notification_outbox_due` | created |
| `integrity_check` | `ok` |
| Existing data | exactly matches (246 history, 3 state, 4 audit log) |

## 5.3 Adding the Option to the Monitoring Service

Only the drop-in `20-history-write.conf` changes. The 5-minute timer and `ai-defense-manager.service` are not changed. The command run after the change is as follows.

⟦C31⟧

> **Run on: VM 230**

⟦C32⟧

> **Run on: VM 230**

⟦C33⟧

## 5.4 Checking the Next Scheduled Run

The settings were changed after the last run (19:37:09 UTC), so we wait for the next run (around 19:42) before checking.

> **Run on: VM 230**

⟦C34⟧

> **Run on: VM 230**

⟦C35⟧

| Item | Result |
|---|---|
| Run with the new settings | 19:42:28 UTC, exit status `0` |
| Monitoring | `OK` (Database, Ollama and Wazuh Relay all `up`) |
| Outbox | 0 rows (because no failure or recovery events occurred) |

# Closing Notes

In Part 91 we connected monitoring failure detection and the notification Outbox in production.

| Item | Result |
|---|---|
| Sending component | separated the destination IP address from the certificate name (`AIDM_SMTP_TLS_SERVER_NAME`) |
| Checks on a temporary DB | from registration to marking as sent, retries, Dead Letter |
| Monitoring CLI | `--enqueue-notifications` (compatible with the old call form) |
| Production DB | created `notification_outbox` (with a backup) |
| Production monitoring | registration into the Outbox is enabled in the 5-minute runs |
| SMTP and worker | still disabled, not running yet |

In the next part, Part 92, we check the notification worker, run it in production, and actually deliver failure and recovery emails.
