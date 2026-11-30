---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 75: Running Real Events Through AI Analysis"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 75 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 74 we restarted the Wazuh Manager, and events reach VM 230 again. Here we run those events through AI analysis.

1. Add tests for the edges of the Wazuh API (authentication, fetch failures, no events, save failures)
2. Fix the mismatch whereby AI analysis is rejected when the `agent_name` and IP addresses added in Part 73 are present
3. Analyze 20 real Wazuh events once with Ollama's `qwen3:8b`
4. Add conditions on the severity of the evidence events and on matching source IPs to IP blocking proposals

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root. When logged in as `aidefense`, become root with `sudo -i`)

> **Caution:** `/opt/ai-defense-manager/tests` and the source files cannot be read as `aidefense`. Run the tests as root (the permissions are not changed).

# Chapter 1: Tests for the Edges of the Wazuh API

## 1.1 The Current Implementation and Tests

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

| Endpoint | Scope | Processing |
|---|---|---|
| `GET /api/v1/wazuh/events` | `read` | fetch events from the Relay |
| `POST /api/v1/wazuh/analyze` | `analyze` | fetch → correlation → threat analysis → defense decision → save history |

The analysis itself is checked by the existing tests, but there were no tests for the HTTP edges (authentication, fetch failures, no events, save failures) or for `GET /api/v1/wazuh/events`.

## 1.2 Adding Tests

We add just one new test file, `tests/test_wazuh_api_edges.py`. No existing source or settings are changed, and there is no connection to the Relay, the Wazuh Manager or the real DB.

> **Run on: VM 230**

⟦C3⟧

| Behavior checked | Result |
|---|---|
| Fetching events | `200` |
| No authentication, invalid token | `401` |
| Insufficient permission | `403` |
| Failure to fetch from the Relay | `502` |
| No events to analyze | `404` |
| Failure to save history | `503` |
| New tests | 10 passed |
| All tests | 68 passed |

# Chapter 2: Fixing the Mismatch in the Input Passed to the AI

## 2.1 Checking Before Running the Analysis

Sending real events to the analysis API calls the AI model and saves the analysis history to the DB. Rather than sending them right away, we first check how the analysis is built.

> **Run on: VM 230**

⟦C4⟧

**As things stood, analysis of real events was expected to fail.** All 100 events fetched from the Relay contain `agent_name`, while `_build_event_payload()` was built to reject any Wazuh event that has any of `agent_name`, `source_ip` or `destination_ip` (a safeguard added in Part 48). Adding these fields in Part 73 was at odds with the input restriction on the AI analysis side.

## 2.2 How to Fix It

> **Run on: VM 230**

⟦C5⟧

> **Run on: VM 230**

⟦C6⟧

`event_sanitizer.py` already replaces IPv4 and IPv6 addresses in event summaries with `[REDACTED_IP]`. Also, `_build_event_payload()` assembles the fields sent to the AI from an allowlist. So we fix it as follows.

- Keep `agent_name` and the IP addresses in `SecurityEvent` and the API response
- Do not put those fields in what is sent to the AI (keep the allowlist)
- Do not reject the whole analysis because the fields are present
- Masking of event summaries stays as before

Two files change: `app/services/ai_analysis.py` and the new test `tests/test_ai_analysis_payload.py`.

## 2.3 Fixing and Testing

> **Run on: VM 230**

⟦C7⟧

The syntax check passed, but because of the way the test module name was specified, the target tests were not found (this is not a test failure). We specify the file with `unittest discover` and check again as root.

> **Run on: VM 230**

⟦C8⟧

| Item checked | Result |
|---|---|
| New tests for what is sent to the AI | 4 passed |
| All tests | 72 passed |
| `ai-defense-manager.service` | `active`, `NRestarts=0` |

The tests confirmed that IPv4 and IPv6 addresses in event summaries are masked and that the host name and IP address fields are not included in what is sent to the AI.

# Chapter 3: Analyzing Real Events Once

## 3.1 Checks Just Before

We check that Ollama has `qwen3:8b`, and that up to 20 real events can all be converted into the form sent to the AI.

> **Run on: VM 230**

⟦C9⟧

| Item | Result |
|---|---|
| Ollama's `qwen3:8b` | present |
| Fetching Wazuh events | 20 |
| Conversion into the form sent to the AI | 20 succeeded (0 rejected) |
| `agent_id` and `agent_name` | present in all |
| Source and destination IPs | none in these 20 |

## 3.2 Analyzing

We call the orchestration agent directly and analyze once with Ollama's `qwen3:8b`. No analysis history is saved, nothing is run through the API, and no defensive actions are taken. The output shows no event IDs, IP addresses, host names or credentials.

> **Run on: VM 230**

⟦C10⟧

| Item | Result |
|---|---|
| Input events | 20 |
| Severity judged by the AI | `low` |
| Confidence | 0.95 |
| Recommended action | `no_action` |
| Evidence events | 18 |
| Correlation clusters | 2 (17 and 2 events), 1 uncorrelated |
| Defense decision | allowed (`no action required`); no action proposal is created |

**We were able to take real Wazuh events through conversion, correlation, AI threat analysis and the defense decision.**

# Chapter 4: Strengthening the IP Blocking Conditions

## 4.1 Whether There Are High-Severity Events

> **Run on: VM 230**

⟦C11⟧

Of the 100 events in the last 24 hours, 0 had severity `high` or `critical` (97 `low`, 3 `info`). We avoid artificially raising the severity and treating them as real events, and check with tests that use synthetic events instead.

## 4.2 How the Current Defense Decision Works

> **Run on: VM 230**

⟦C12⟧

> **Run on: VM 230**

⟦C13⟧

| Conditions already guaranteed | Conditions to add |
|---|---|
| Blocking targets are global IPs only; TTL is 1–900 seconds | the severity of every evidence event is `high` or `critical` |
| Two or more pieces of evidence, within the same correlation cluster | two or more evidence events whose source IP matches the target IP |
| Confidence 0.90 or higher; the proposal's severity is `high` or `critical` | when the conditions are not met, reject and create no action proposal |
| Action proposals are always `PENDING` and need human approval | |

Until now, only the severity of the AI's proposal was checked; neither the severity of the evidence events themselves nor whether the IP to be blocked actually appears in the evidence was checked.

## 4.3 Adding the Conditions

Two files change: `app/agents/defense_policy.py` and `tests/test_defense_policy_agent.py`.

> **Run on: VM 230**

⟦C14⟧

| Tests | Result |
|---|---|
| `DefensePolicyAgent` | 17 passed (including the 3 added) |
| All tests | **75 passed** |

The 3 added tests reject evidence events whose severity is not `high`, reject when the target IP does not match the source IPs of the evidence, and reject when fewer than two source IPs match.

# Closing Notes

In Part 75 we made it possible to run real events through AI analysis and strengthened the IP blocking conditions.

| Item | Result |
|---|---|
| Edges of the Wazuh API | 10 new tests (`200`, `401`, `403`, `404`, `502`, `503`) |
| What is sent to the AI | `agent_name` and IPs are not sent, but their presence does not cause the analysis to be rejected |
| Analysis of real events | 20 events, `low`, confidence 0.95, `no_action` |
| IP blocking conditions | added evidence severity and source IP matching |
| Tests | all 75 passed |

In the next part, Part 76, we build a mechanism for approving and rejecting action proposals awaiting approval.
