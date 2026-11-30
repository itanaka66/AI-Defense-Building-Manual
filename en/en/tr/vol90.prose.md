---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 90: The Mail Sending Component and the Notification Worker"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 90 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 89 we made it possible for VM 230 to connect to Postfix (`192.168.0.155`) over TLS. Here we do the following.

1. Build the mail sending component (the SMTP sending module) and the worker that picks notifications up from the Outbox and sends them
2. On the Postfix side, bind the AI Defense Manager's sender address to an authentication user
3. Save the SMTP settings and credentials in a dedicated file on VM 230
4. Confirm an authenticated connection and send just one test email

| Item | Setting |
|---|---|
| SMTP server | `192.168.0.155:587` |
| Encryption | STARTTLS required, certificate verified |
| Sender | `noreply@easywrider.com` |
| Recipient | `test@gmail.com` |
| Authentication | Postfix's existing SMTP AUTH user |
| Libraries | Python's standard `smtplib` and `email.message` (nothing added) |

The notification feature is not enabled yet in this part (`AIDM_SMTP_ENABLED=false`).

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)
  - **Postfix server**: `192.168.0.155` (root)

> **Caution:** Do not leave the SMTP authentication password on screen, in chat or in the command history. In the steps in this part, the password is saved with input that is not displayed.

# Chapter 1: Building the Sending Component and the Worker

## 1.1 Checking the Current Design

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

## 1.2 Building Them

We add SMTP setting fields, and build a sending module with STARTTLS and certificate verification, and a worker that calls the Outbox's lease pick-up, success and failure processing. SMTP communication is replaced with stand-ins for testing. It is built on the safe side: when there are no settings, nothing is sent.

> **Run on: VM 230**

⟦C3⟧

The 5 SMTP unit tests passed (STARTTLS required, certificate verification, checking the combination of credentials, the body of failure and recovery emails, and safe defaults when disabled).

## 1.3 Integration Tests

> **Run on: VM 230**

⟦C4⟧

The 19 integration tests passed. We confirmed sending success, retries on failure, configuration errors, not opening the DB when disabled, and that no SMTP server responses or secrets remain in error contents.

> **Run on: VM 230**

⟦C5⟧

All 255 passed.

## 1.4 Fixing How the Worker Handles Leases

A review found that the worker ignored the result of finalizing the lease after a successful send. Even when `mark_notification_sent()` could not update because the lease had expired or the like, it was counted as a success.

> **Run on: VM 230**

⟦C6⟧

Furthermore, because up to 10 were picked up together with a 120-second lease and sent in order, the later notifications could run out of lease. We fix it as follows.

1. Pick up and send one at a time, securing the lease time for each notification from the point its sending starts
2. Check the return value of `mark_notification_sent()`, and do not count it as a success if it could not be finalized
3. Report notifications that could not be finalized as `unconfirmed`

> **Run on: VM 230**

⟦C7⟧

> **Run on: VM 230**

⟦C8⟧

The processing that adds the tests stopped because it called `python` (VM 230 has no `python`), and furthermore the `@patch` just before the added test became attached to the new test, shifting the number of stand-in arguments so that existing tests also failed. It was a problem with the position of the test decorators, not with the worker itself.

> **Run on: VM 230**

⟦C9⟧

> **Run on: VM 230**

⟦C10⟧

The 6 worker tests (including a test for when finalizing the lease fails), the 20 SMTP and Outbox tests, and all 256 tests passed.

# Chapter 2: Setting Up Postfix Authentication

## 2.1 The Current Settings

> **Run on: VM 230**

⟦C11⟧

From VM 230, TCP to port 587 works, but the SMTP environment variables, authentication, sender and recipient are not set yet.

> **Run on: Postfix server**

⟦C12⟧

> **Run on: Postfix server**

⟦C13⟧

VM 230 (`192.168.0.221`) was not in Postfix's `mynetworks`, and the relay restriction was `permit_sasl_authenticated, reject_unauth_destination`. **Relaying to Gmail requires SMTP authentication.** We do not loosen the restrictions so that relaying works without authentication.

## 2.2 The Sender Address and the Authentication User

> **Run on: Postfix server**

⟦C14⟧

> **Run on: Postfix server**

⟦C15⟧

> **Run on: Postfix server**

⟦C16⟧

> **Run on: Postfix server**

⟦C17⟧

| Item | State |
|---|---|
| SMTP AUTH user | `app-sender@smtp-relay.easywrider.com` (Cyrus SASL) |
| Registered sender | `app-sender@easywrider.com` |
| Sender we want | `noreply@easywrider.com` (not registered) |
| Upstream relay | an Amazon SES SMTP relay (port 587, TLS with certificate verification) |

In the original build, we confirmed that `easywrider.com` was Verified in Amazon SES before proceeding.

## 2.3 Binding the Sender

After taking a backup of the original map, we bind `noreply@easywrider.com` to the existing SMTP AUTH user. The existing `app-sender@easywrider.com` is kept as it is.

> **Run on: Postfix server**

⟦C18⟧

> **Run on: Postfix server**

⟦C19⟧

`noreply@easywrider.com` → `app-sender@smtp-relay.easywrider.com` was registered, the existing sender remained, and the permissions of the map DB and the state of Postfix were normal.

# Chapter 3: VM 230 Settings and Connection Checks

## 3.1 Creating the Settings File

> **Run on: VM 230**

⟦C20⟧

> **Run on: VM 230**

⟦C21⟧

The AI Defense Manager service had no SMTP environment variables and no systemd environment file specified. To prepare the settings without restarting the service, we create a dedicated environment file, `/etc/ai-defense-manager/smtp.env`. The service user is `ai-defense`, so the file is `root:ai-defense`, `640`, and the password is saved with input that is not displayed. At this stage it is set to `AIDM_SMTP_ENABLED=false`.

> **Run on: VM 230**

⟦C22⟧

> **Caution:** In the original build, the environment file created by this script had a place where the characters `\n` were written as is instead of a newline. It is fixed in Part 91.

## 3.2 Name Resolution and TLS

> **Run on: VM 230**

⟦C23⟧

From VM 230, TCP to `192.168.0.155:587` works, but `smtp-relay.easywrider.com` could not be resolved by DNS. Without changing DNS or disabling TLS certificate verification, we connect by IP address while verifying the certificate's host name as `smtp-relay.easywrider.com`.

> **Run on: VM 230**

⟦C24⟧

The certificate's CN was `smtp-relay.easywrider.com` (issuer Let's Encrypt), and host name and CA verification succeeded.

## 3.3 An Authenticated Connection

> **Run on: VM 230**

⟦C25⟧

| Item checked | Result |
|---|---|
| TCP 587 | succeeded |
| EHLO, STARTTLS, EHLO after TLS | succeeded |
| SMTP AUTH | succeeded |

## 3.4 Sending One Test Email

The AI Defense Manager's notification feature is not enabled; this is a single send using TLS and SMTP AUTH.

> **Run on: VM 230**

⟦C26⟧

The result was `SMTP_SEND=ACCEPTED` (accepted by the relay server), and in the original build we confirmed that it arrived in the `test@gmail.com` inbox. The path is AI Defense Manager (VM 230) → Postfix (`192.168.0.155:587`) → the upstream Amazon SES relay → Gmail.

# Closing Notes

In Part 90 we built the mail sending component and the notification worker, and delivered a test email.

| Item | Result |
|---|---|
| Sending component and worker | STARTTLS, certificate verification, one-at-a-time leases, `unconfirmed` when it cannot be finalized |
| Tests | all 256 passed |
| Postfix | bound `noreply@easywrider.com` to the existing SMTP AUTH user |
| VM 230 settings | `/etc/ai-defense-manager/smtp.env` (`root:ai-defense`, `640`, still disabled) |
| Test email | arrived in Gmail |

In the next part, Part 91, we connect monitoring failure detection and the notification Outbox in production.
