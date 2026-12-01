---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 98: HTTP Tests Through the Real Orchestrator and a Diff Audit"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 98 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 97 we replaced the orchestrator with a stand-in and confirmed that the report goes into the HTTP response. Here we do the following.

1. Send an analysis request over HTTP to the shadow API through the real `SecurityAnalysisOrchestrator` and `SecurityReportAgent`
2. Audit the differences between the production and shadow sources, and confirm there are no unintended changes other than the fifth agent
3. Investigate the case where Japanese characters in a test report appeared to be missing

Only the LLM analysis is replaced with a fixed test response, saving to the DB is stopped, and there is no connection to Ollama or Wazuh. The production process (PID 724) is not touched.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: The Production and Shadow Processes

> **Run on: VM 230**

⟦C0⟧

> **Run on: VM 230**

⟦C1⟧

| Item | Production | Shadow |
|---|---|---|
| PID | 724 | 21984 |
| Port | 8000 | 8001 |
| Working directory | `/opt/ai-defense-manager` | an independent directory |
| User | ai-defense | ai-defense |

Production starts `app.main:app` from `/opt/ai-defense-manager`, and `PYTHONPATH` is not set. Python sources do not appear in `/proc/724/maps` because Python does not memory-map its sources.

# Chapter 2: Going Through the Real Orchestrator

## 2.1 Processing Order and External Connections

> **Run on: VM 230**

⟦C2⟧

> **Run on: VM 230**

⟦C3⟧

The orchestrator processes in the following order.

1. `IncidentCorrelationAgent.analyze()`: event correlation
2. `ThreatAnalysisAgent.analyze()`: threat analysis
3. `DefensePolicyAgent.evaluate()`: the server-side policy decision
4. `SecurityReportAgent.generate()`: the fifth agent's report
5. The four results are put into `SecurityAnalysisResult`

The fifth agent runs after the policy decision, and there is no processing that executes actions. Threat analysis calls log analysis with `await`, which connects to the LLM further down, so only that is replaced.

> **Run on: VM 230**

⟦C4⟧

> **Run on: VM 230**

⟦C5⟧

> **Run on: VM 230**

⟦C6⟧

## 2.2 The HTTP Test

We prepare two events from the same agent, in the same category, within 10 minutes, to form a correlation cluster. The fixed LLM response is `NOTIFY`, and no executing actions such as blocking are used. The notification proposal is allowed by the policy but ends up requiring human approval.

> **Run on: VM 230**

⟦C7⟧

| Item checked | Result |
|---|---|
| HTTP response | 200 |
| Japanese report | OK |
| 2 events, evidence event IDs | match |
| Incident correlation | both succeeded |
| Defense policy | allowed (`notify`) |
| Request for human approval | True |
| Calls to the replacement LLM analysis | 1 |
| Saving to the DB, communication with Ollama and Wazuh | stopped |

The notification action was only proposed, not executed.

> **Caution:** In this test's output, `REPORT_SUMMARY` appeared to show the end of the Japanese test input `シャドウ環境の統合テスト用通知提案` ("notification proposal for the shadow environment integration test") as `知提案`, with characters missing. We investigate this in Chapter 4.

## 2.3 The DB After the Test

> **Run on: VM 230**

⟦C8⟧

The shadow DB had `integrity_check` `ok`, 0 foreign key violations, and analysis history still at 4, so the HTTP test did not add history. The production DB was also `ok`, and both the production and shadow APIs were running normally.

# Chapter 3: Auditing the Differences Between Production and Shadow

> **Run on: VM 230**

⟦C9⟧

| Item | Result |
|---|---|
| Number of Python files | 39 in production, 39 in shadow |
| Files present on only one side | 0 |
| Files with different contents | 1 (`app/services/analysis_history.py`) |
| The fifth agent's two files | identical |
| Orchestrator, API, response schema | SHA-256 matches |

> **Run on: VM 230**

⟦C10⟧

The only difference was the one `DB_PATH` line in `analysis_history.py`, the change made to separate the shadow DB (Part 96). It is not a change to the application's processing.

> **Run on: VM 230**

⟦C11⟧

The SHA-256 of `requirements.lock` matched, and the non-Python files inside `app/` matched in both number and content. For the fifth agent's source and the dependency packages, there are no unintended changes present only in the shadow environment.

# Chapter 4: Investigating the Missing Japanese Characters

## 4.1 The Sanitizer

> **Run on: VM 230**

⟦C12⟧

SecurityReportAgent does not process strings itself; it passes them to `sanitize_analysis_text()`. The actual removal processing is `_sanitize_text()` inside it.

> **Run on: VM 230**

⟦C13⟧

On screen, both input and output showed `知提案`, and the result was `UNCHANGED: True`. Python strings cannot be changed, so the sanitizer did not rewrite the original string. We check with Unicode code points whether characters were lost during terminal input or display.

> **Run on: VM 230**

⟦C14⟧

| Item checked | Result |
|---|---|
| Input `通知` | U+901A U+77E5 |
| Output `通知` | U+901A U+77E5 |
| Input and output of a long Japanese sentence | exactly match |

The sanitizer processes control characters, credentials, API keys, email addresses, IP addresses and so on, but has no rule that selectively deletes Japanese characters.

## 4.2 Before and After Creating the Report

> **Run on: VM 230**

⟦C15⟧

At all three stages, Unicode input, `sanitize_analysis_text()` and `SecurityReportAgent._clean()`, the code points of `通知提案` matched exactly. No cause of missing characters was found in the report-creating processing.

## 4.3 The Input of the Earlier HTTP Tests

> **Run on: VM 230**

⟦C16⟧

In the earlier HTTP tests, the input was `proposal.summary` = `Test analysis` and `report.summary` = `HTTP integration security report`, so the Japanese `通知提案` had not actually been checked. `シャドウ環境の統合テスト用通知提案` in Chapter 2 is a string set in separate execution code. Within the build records, a check of the Japanese string that includes the HTTP response has not been completed.

# Closing Notes

In Part 98 we ran HTTP tests through the real orchestrator and audited the differences between production and shadow.

| Item | Result |
|---|---|
| HTTP test through the real orchestrator | 200; correlation, policy and report normal; human approval required |
| DB | shadow history not increased; production and shadow both `ok` |
| Differences | only the one `DB_PATH` line in `analysis_history.py` |
| Dependency packages | `requirements.lock` matches |
| Japanese characters | not lost by the sanitizer or report processing; a check including the HTTP boundary is not yet done |
| Deployment to production | not yet (PID 724 still runs the old code) |

In the next part, Part 99, we recheck everything including the report language, and run a real LLM through the shadow environment.
