---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 99: Running a Real LLM Through the Shadow Environment"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 99 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 98, in the shadow environment (`127.0.0.1:8001`), we replaced the LLM analysis with a fixed test response and checked the fifth agent's report. Here we do the following.

1. Recheck the normal flow, including the report language (`requested_language`)
2. Confirm that the fifth agent rejects contradictory input (8 error cases)
3. Run from analysis to report using the real Ollama (`qwen3:8b`)
4. Confirm that a notification proposal waits for human approval
5. Run the same defense policy, approval and execution gateway tests as production in the shadow environment

The production process and the production DB are not touched. Every test is run with saving to the DB, defensive actions and sending notifications stopped.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root. The shadow area `/var/tmp/ai-defense-manager-shadow` can only be entered as root, so nothing is run as the `aidefense` user)

# Chapter 1: Rechecking the Fifth Agent

## 1.1 The Normal Flow and the Report Language

The field name for the report language is `requested_language`, not `language`. We load the shadow source directly, replace only the LLM analysis with a fixed response, and check through to the HTTP response.

> **Run on: VM 230**

⟦C0⟧

| Item checked | Result |
|---|---|
| Report creation, Japanese summary | PASS (no missing characters) |
| `requested_language` | `ja` |
| Event count, evidence IDs, correlation, policy decision | PASS |
| Saving to the DB | stopped |

This test confirmed that the "missing Japanese characters" of Part 98 are not actually missing.

## 1.2 Error Cases

We pass input that contradicts the correlation result or the policy decision, and check whether report creation is rejected.

> **Run on: VM 230**

⟦C1⟧

| Test | Result |
|---|---|
| Duplicate correlated event IDs | PASS |
| Unknown correlated event ID | PASS |
| Missing correlated event | PASS |
| Duplicate uncorrelated event IDs | PASS |
| Duplicate request event IDs | PASS |
| Duplicate evidence event IDs | PASS |
| Allow decision contradicting the action proposal | PASS |
| Deny decision contradicting the action proposal | PASS |

# Chapter 2: Running a Real LLM

## 2.1 Connection Target and Model

The shadow API was started with the Ollama endpoint set to `127.0.0.1:1` (an unreachable target), but when the settings are read from standalone Python, the real Ollama (`192.168.0.180:11434`) is configured. The model used by the analysis service is `qwen3:8b`.

> **Run on: VM 230**

⟦C2⟧

We confirmed that Ollama has `qwen3:8b` and that the shadow API still points to `127.0.0.1:1`.

## 2.2 Testing Only the LLM Analysis

We pass one synthetic event (`source="internal"`) directly to `analyze_events()` from the shadow source. The API is not used and nothing is saved to the DB.

> **Run on: VM 230**

⟦C3⟧

Inference with `qwen3:8b` succeeded and passed schema validation and matching against the input event IDs (confidence 0.85, recommendation `no_action`).

## 2.3 Running from Analysis to Report

The orchestrator processes in this order: correlation → threat analysis by the real LLM → server-side policy decision → the fifth agent's report. We run the whole flow with saving to the DB, defensive actions and notifications stopped.

> **Run on: VM 230**

⟦C4⟧

| Item checked | Result |
|---|---|
| Ollama inference | PASS |
| Correlation | PASS (2 events into one group) |
| Threat analysis, evidence IDs (2) | PASS |
| Policy decision | allow (no action proposal) |
| Report (Japanese) | PASS |
| DB writes, defensive actions, notifications | none occurred |

The LLM found 2 high-severity events but chose `no_action` with confidence 0.85. This shows that the LLM merely finding events does not lead to a defensive action.

## 2.4 A Notification Proposal

So that the result does not depend on the variability of the LLM's judgment, we use a fixed `notify` (notification) proposal to check from the policy decision through to the report.

> **Run on: VM 230**

⟦C5⟧

| Item | Result |
|---|---|
| Policy decision | allow |
| Action proposal | `notify`, approval status `pending` |
| Human approval | required |
| Sending notifications, executing actions, DB writes | none |

We confirmed that even when the AI proposes a notification, it is not sent without human approval.

# Chapter 3: Running the Production Tests in the Shadow Environment

## 3.1 The Defense Policy

The test files had not been copied to the shadow environment. We copy the production test files to the shadow environment without changing their contents.

> **Run on: VM 230**

⟦C6⟧

So that `unittest` can load the test directory, we place an empty `__init__.py` and run the tests.

> **Run on: VM 230**

⟦C7⟧

All 17 defense policy tests passed (rejecting private IPs, rejecting confidence below 0.90, rejecting when the evidence and the IP do not match, and so on).

## 3.2 Approval and the Execution Gateway

> **Run on: VM 230**

⟦C8⟧

All 65 tests passed: 5 integration tests of the approval API and 60 tests of the execution gateway (state transitions, DB, cancellation, recovery, expiry).

# Conclusion

In Part 99, we ran a real LLM through the shadow environment and ran the same tests as production.

| Item | Result |
|---|---|
| Fifth agent | normal flow, `requested_language`, 8 error cases PASS |
| Real LLM (`qwen3:8b`) | analysis through report PASS. Even when events are found, `no_action` means no action proposal |
| Notification proposal | waits for approval (`pending`) even when allowed |
| Same tests as production | defense policy 17, approval and execution gateway 65 PASS |
| Production | not changed |

In the next part, Part 100, we build a mock execution adapter with no side effects and check the flow from approval through execution, cancellation, expiry and recovery on the shadow DB.
