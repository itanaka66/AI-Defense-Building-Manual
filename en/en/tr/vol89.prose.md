---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 89: Setting Up the Mail Relay Server"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 89 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 88 we built a place for notifications before they are sent (the Outbox). Here we decide where notifications go, and get the server that relays mail into a usable state.

| Decision | Details |
|---|---|
| Notification method | email (SMTP) |
| Relay server | the existing Postfix (`192.168.0.155`); no external mail service or new SMTP server is added |
| Encryption | STARTTLS on port 587, with certificate verification |
| Credentials | not stored in the DB; managed in a dedicated file |

In this part we fix Postfix's start failure on its side and go as far as confirming that VM 230 can connect over TLS. No mail is sent.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)
  - **Postfix server**: `192.168.0.155` (root; the prompt is `root@postfix`)

> **Caution:** Check Postfix's settings (`postconf` and the like) on the Postfix server, and check connections on VM 230. Confirm where you are from the prompt.

# Chapter 1: Deciding How to Send

> **Run on: VM 230**

⟦C0⟧

For sending notifications, the existing `httpx 0.28.1` can be used, but there was no mechanism for managing notification destinations or notification credentials. Settings can be passed as environment variables beginning with `AIDM_`, without relying on a `.env` file. In the original build, the first notification destination was made **email (SMTP)**, using the Postfix running on `192.168.0.155` as the relay server.

# Chapter 2: Why Postfix Cannot Be Reached

## 2.1 Connecting from VM 230

> **Run on: VM 230**

⟦C1⟧

From VM 230 (`192.168.0.221`), none of Postfix's (`192.168.0.155`) SMTP ports 25, 465 or 587 could be reached.

## 2.2 The State of Postfix

> **Run on: Postfix server**

⟦C2⟧

Postfix had failed to start. The cause was the following setting.

⟦C3⟧

This was because `192.168.0.155` had not yet been assigned to the interface when Postfix started. Now `192.168.0.155/24` is assigned to `eth0`.

> **Run on: Postfix server**

⟦C4⟧

`postfix check` now succeeds.

## 2.3 How the Network Starts

> **Run on: Postfix server**

⟦C5⟧

> **Run on: Postfix server**

⟦C6⟧

The network settings are in `/etc/network/interfaces` (ifupdown2), and both `networking` and `systemd-networkd` were running. In addition, there was the following configuration error.

⟦C7⟧

> **Run on: Postfix server**

⟦C8⟧

IPv4 is set statically with ifupdown2, and IPv6 was written as `inet6 auto`, but on this server the IPv6 address and default route were correctly set by the kernel from router advertisements (RA).

# Chapter 3: Fixing Postfix

## 3.1 Fixing the IPv6 Setting

We remove only the `inet6 auto` line and leave it to the kernel's automatic configuration from RA. The static IPv4 address, gateway, IPv6 address and RA settings are not changed, and the network is not restarted.

> **Run on: Postfix server**

⟦C9⟧

The `ifquery` error disappeared, and IPv4 `192.168.0.155/24` and the IPv6 address stayed as they were. A backup of the original settings was also taken.

## 3.2 Fixing Postfix's Start Order

> **Run on: Postfix server**

⟦C10⟧

Postfix's systemd unit only waited for `network.target`, not for interface configuration to complete. We add an override just for Postfix so that it starts after `networking.service`.

⟦C11⟧

> **Run on: Postfix server**

⟦C12⟧

Postfix became `active (running)` and started listening on the SMTP Submission port **587** (`192.168.0.155:587` and `127.0.0.1:587`). It does not listen on 25 or 465.

# Chapter 4: Checking with TLS

## 4.1 From Inside the Postfix Server

> **Run on: Postfix server**

⟦C13⟧

STARTTLS on 587 and TLS 1.3 worked, the certificate matched `smtp-relay.easywrider.com`, and it was `Verification: OK`.

## 4.2 From VM 230

> **Run on: VM 230**

⟦C14⟧

| Item checked | Result |
|---|---|
| TCP 587 | reachable |
| TLS | 1.3 |
| Certificate | `smtp-relay.easywrider.com`, verification `OK` |

# Closing Notes

In Part 89 we got the mail relay server (Postfix) into a usable state.

| Item | Result |
|---|---|
| Notification method | email (SMTP, port 587, STARTTLS) |
| Postfix start failure | the `inet_interfaces` address did not exist yet at startup |
| Fix | removed `inet6 auto` from `/etc/network/interfaces`, and made Postfix start after `networking.service` |
| From VM 230 | TCP 587, TLS 1.3 and certificate verification succeeded |

In the next part, Part 90, we build the mail sending component and the notification worker, set up Postfix authentication, and send one test email.
