---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 73: Testing Rejected Actions and Passing Source IPs Through"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 73 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 72 we built the defense decision into the analysis orchestration and made the API return it. Here we do the following.

1. Check with tests that a rejected action does not end up awaiting approval or executable, even if it contains an IP address or a TTL
2. Pass the Wazuh alert fields `agent.name` (agent name), `data.srcip` (source IP) and `data.dstip` (destination IP) from the Relay (VM 220) all the way to the `SecurityEvent` of the AI Defense Manager (VM 230)
3. Restart the Relay to apply the new fields, and try fetching them from VM 230

Even though `SecurityEvent` now holds IP addresses and the like, the fields passed to the LLM remain the allowlist decided in Parts 48 and 54 (they are not passed to the LLM).

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)
  - **VM 220**: security-core (root)

# Chapter 1: Tests for Rejected Actions

## 1.1 How the Current Tests Are Built

> **Run on: VM 230**

⟦C0⟧

## 1.2 Adding Tests

We put the test IP address `203.0.113.10` and a TTL of `300` seconds into a rejected proposal, and check that even if the values remain in the history, both the proposal state and the approval decision stay `rejected`. Only `tests/test_analysis_history_policy.py` changes.

> **Run on: VM 230**

⟦C1⟧

| Item | Saved value |
|---|---|
| `action_proposals.status` | `rejected` |
| `requires_human_approval` | `1` |
| `action_approvals.decision` | `rejected` |

All 49 tests passed. An IP address or TTL remaining in the history is kept distinct from an action being executable.

> **Caution:** The current AI Defense Manager has no approval API, no processing that picks up approved actions, no blocking instructions to a firewall and no processing that executes actions. When an execution feature is built in the future, always require `status = 'pending'`, `decision = 'approved'` and completed human approval.

# Chapter 2: Finding Where the Source IP Is Dropped

## 2.1 The Conversion on VM 230

> **Run on: VM 230**

⟦C2⟧

`_convert_alert()` on VM 230 did not extract `agent.name`, the source IP or the destination IP. On the other hand, `SecurityEvent` already has the fields `agent_name`, `source_ip` and `destination_ip`.

## 2.2 The Fields the Relay Allows

> **Run on: VM 220**

⟦C3⟧

The Relay's `ALLOWED_FIELDS` was limited to the following seven fields (Part 49).

⟦C4⟧

Fields not in this list are excluded from retrieval at the point of searching the Indexer. `sanitize_alert()` also returns only allowed fields. Fixing only VM 230 would not deliver the IP addresses, so we fix both VM 220 and VM 230.

## 2.3 Whether the Indexer Has the Fields

The Relay's credentials are passed only when the Relay service runs (systemd's `LoadCredential`). They are not visible from an ordinary root shell.

> **Run on: VM 220**

⟦C5⟧

Using the same way of passing them, a temporary read-only process queries the Indexer and only counts whether the three fields exist in alerts from the last 7 days. Event bodies, IP addresses and credentials are not displayed.

> **Run on: VM 220**

⟦C6⟧

| Field | Last 7 days | Handling |
|---|---|---|
| `agent.name` | `PRESENT` | add to what is retrieved |
| `data.srcip` | `PRESENT` | add to what is retrieved |
| `data.dstip` | `NOT FOUND` | add as an optional field (`None` when there is no value) |

# Chapter 3: Adding the Three Fields

The following three files change.

| Where | File | Contents |
|---|---|---|
| VM 220 | `/opt/ai-defense-relay/relay.py` | add the three to the allowed fields, and check the length of `agent.name` and the format of IP addresses |
| VM 230 | `app/services/wazuh_relay.py` | put the three fields into `SecurityEvent`; invalid IPs are rejected by the existing Pydantic validation |
| VM 230 | `tests/test_wazuh_relay.py` (new) | conversion of a correct IP and agent name, no destination IP, rejection of invalid values, compatibility of existing fields |

## 3.1 Fixing the Relay

> **Run on: VM 220**

⟦C7⟧

`agent.name`, `data.srcip` and `data.dstip` are now in the allowed fields, along with validation of the IP address format. The Relay service has not been restarted.

## 3.2 The Conversion and Tests on VM 230

> **Run on: VM 230**

⟦C8⟧

| Item checked | Result |
|---|---|
| Conversion to `agent_name`, `source_ip` and `destination_ip` | done |
| New tests | 9 passed |
| All tests | 58 passed |
| Python syntax check | passed |
| `ai-defense-manager.service` | `active` (not restarted) |

# Chapter 4: Applying It to the Relay and Fetching

## 4.1 Differences from the Running Relay

> **Run on: VM 220**

⟦C9⟧

The syntax check passed. The running Relay process was started before the source was changed, so the three new fields are not applied yet.

## 4.2 Restarting the Relay

> **Run on: VM 220**

⟦C10⟧

The restart finished and the PID changed to `210402`. The listener was not visible in `ss` right afterwards, so we check again.

> **Run on: VM 220**

⟦C11⟧

We confirmed that it is listening on port 8765.

> **Caution:** Connecting to the Relay over HTTPS directly from VM 220 returns `403`. This is because the Relay requires both that the client IP is `ALLOWED_CLIENT` (`192.168.0.221` = VM 230) and a correct Bearer token (the same applies to `/health`). It is not a fault. Check from VM 230.

## 4.3 Fetching from VM 230

> **Run on: VM 230**

⟦C12⟧

The destination is `https://192.168.0.220:8765/`, and the CA certificate and Bearer token are read from dedicated files. Instead of writing our own authentication processing, we use the existing `fetch_wazuh_events()`.

> **Run on: VM 230**

⟦C13⟧

We fetch up to 100 events from the last 60 minutes. The only communication is an HTTPS GET to the Relay; there is no DB access or service restart.

> **Run on: VM 230**

⟦C14⟧

The GET with TLS and authentication succeeded, but 0 events were fetched. We widen the period to 24 hours.

> **Run on: VM 230**

⟦C15⟧

Even over 24 hours there were 0 events. Whether the three fields arrive with real events has not been confirmed yet. We investigate the cause in Part 74.

# Closing Notes

In Part 73 we added tests for rejected actions and made it possible to pass source IPs and the like from the Relay to VM 230.

| Item | Result |
|---|---|
| Rejected actions | stay `rejected` even with an IP and TTL (all 49 passed) |
| Relay | allows `agent.name`, `data.srcip` and `data.dstip` and checks their format; restarted to apply |
| VM 230 | converts the three fields into `SecurityEvent` (all 58 passed) |
| VM 230 to the Relay | fetching with TLS and Bearer authentication succeeded, but there were 0 events in the last 24 hours |

In the next part, Part 74, we investigate why there were 0 events.
