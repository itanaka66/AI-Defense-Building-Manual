---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 94: The Fifth Agent: SecurityReportAgent"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 94 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 93 we built daily DB backups. Here we build the last remaining of the five agents in the original plan: the fifth, "an agent that creates security reports" (SecurityReportAgent).

| Agent | State |
|---|---|
| LogAnalysisAgent (log analysis) | built |
| ThreatAnalysisAgent (threat analysis) | built |
| IncidentCorrelationAgent (incident correlation analysis) | built |
| DefensePolicyAgent (deciding on defense proposals) | built |
| SecurityReportAgent (security reports) | built in this part |

SecurityReportAgent is **an agent that assembles reports by fixed steps, without calling an LLM anew**. This is to prevent severity or policy decisions from changing through the AI reinterpreting them, and to include in the report only the finalized results of the other four agents.

- Combine the results of the four agents (severity, confidence, evidence events, correlated incidents)
- State the result of the defense policy decision, showing the analysis result and the server-side decision separately
- State what has not been confirmed and the constraints of the analysis
- Use a machine-readable JSON form, supporting both Japanese and English
- Process IP addresses, email addresses, credentials and the like with the existing sanitizer
- Never take defensive actions or change approval states

In this part, the running service (`ai-defense-manager.service`) is not restarted and no DB tables are added.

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

The Wazuh analysis API also uses the same `SecurityAnalysisResponse` as `/api/v1/analysis` and goes through the same orchestrator. Adding the report to the orchestrator's result and the shared response reflects it in both APIs. It is not connected to the approval API or the execution gateway.

> **Run on: VM 230**

⟦C4⟧

The existing tests create `SecurityAnalysisResult` directly, so making the report field required would break compatibility. We allow the report to be omitted in existing tests and external stand-ins, and design it so that the real orchestrator always has SecurityReportAgent create the report.

# Chapter 2: Building It

## 2.1 The Agent and Integration

> **Run on: VM 230**

⟦C5⟧

We created the report schema (`app/schemas/security_report.py`) and the agent itself (`app/agents/security_report.py`), and built them into the orchestrator and the shared response.

## 2.2 Existing Tests

> **Run on: VM 230**

⟦C6⟧

The 25 related existing tests passed. Authentication of the analysis API and the Wazuh API, error handling for history saving, and compatibility with the policy decision are maintained.

## 2.3 Dedicated Tests

> **Run on: VM 230**

⟦C7⟧

The 8 dedicated tests passed (Japanese and English reports, masking of secrets, verification of consistency of the correlation data, a safe report when the policy rejects, and the report not changing).

> **Run on: VM 230**

⟦C8⟧

All 266 passed.

## 2.4 Checking Git

> **Run on: VM 230**

⟦C9⟧

> **Run on: VM 230**

⟦C10⟧

`/opt/ai-defense-manager` was not a Git repository, and there was no `.git` in the parent directories either. This directory is placed as a copy for running the application. Running `git init` here would create a separate Git history unrelated to the original repository, so we do not do it.

# Chapter 3: Confirming That the Report Is in the HTTP Response

> **Run on: VM 230**

⟦C11⟧

`report` has been added to the API response schema, but the current API tests' stand-in results contain no report. The existing tests passing alone cannot show that the actual report JSON comes out in the HTTP response.

> **Run on: VM 230**

⟦C12⟧

We build the report into the tests' shared result `make_result()`, and check both the normal analysis API and the Wazuh API through FastAPI's actual JSON conversion.

> **Run on: VM 230**

⟦C13⟧

The 9 tests in `tests.test_security_analysis_api` (including the added HTTP tests) passed, confirming that the report JSON comes out in both APIs.

> **Run on: VM 230**

⟦C14⟧

All 266 passed.

# Closing Notes

In Part 94 we built the fifth agent, SecurityReportAgent, and the five agents of the original plan are now all present in the code.

| Item | Result |
|---|---|
| SecurityReportAgent | reports by fixed steps without calling an LLM (Japanese and English) |
| Integration | the orchestrator and the shared response (the analysis API and the Wazuh API) |
| Tests | 8 dedicated, 9 HTTP, all 266 passed |
| Running service | not restarted yet (the new code is not in the production process) |
| Git | `/opt/ai-defense-manager` is outside Git management |

In the next part, Part 95, we examine whether the running API uses the new code, and proceed with checks before putting it into production.
