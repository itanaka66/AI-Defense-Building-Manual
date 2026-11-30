---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 72: Building the Defense Decision into the Orchestrator and Connecting It to the API"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 72 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". Up to Part 71 we built five agents: log analysis, threat analysis, event correlation, analysis orchestration and defense decision. Here we make them usable from the API.

1. Build the defense decision agent (`DefensePolicyAgent`) into the analysis orchestration agent (`SecurityAnalysisOrchestrator`)
2. Change how the analysis history is saved so that it is based on the **server-side defense decision**, not on the AI's proposal
3. Route the two analysis APIs through the orchestration agent and return the defense decision result in the response
4. Check authentication and the JSON shape with integration tests over HTTP

Defensive actions are not executed automatically. This part also does not write to the production DB, communicate with Wazuh or Ollama, or restart services.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root. When logged in as `aidefense`, become root with `sudo -i`)

# Chapter 1: Building the Defense Decision into the Orchestration Agent

## 1.1 Examining How the Orchestrator and the API Connect

> **Run on: VM 230**

⟦C0⟧

Neither of the two current APIs (`/api/v1/analysis`, `/api/v1/wazuh/analyze`) went through the orchestration agent or the defense decision agent; both called `analyze_events()` directly. The orchestration agent also only returned the analysis proposal and the correlation result, and made no defense decision. So first we add the defense decision inside the orchestration agent.

⟦C1⟧

> **Run on: VM 230**

⟦C2⟧

## 1.2 Building It In

Only the following two files change.

| File | Change |
|---|---|
| `app/agents/security_analysis_orchestrator.py` | accepts a `DefensePolicyAgent` and calls `evaluate()` after the analysis |
| `tests/test_security_analysis_orchestrator.py` | adds tests for the defense decision allowing and rejecting, how exceptions propagate, and call counts |

The orchestration agent's result (`SecurityAnalysisResult`) now holds three things: `proposal` (the AI's analysis proposal), `correlation` (the correlation result) and `policy_decision` (the defense decision result). Even if the defense decision rejects, the AI's analysis result is kept. `TEMPORARY_BLOCK_IP` remains a proposal awaiting approval.

> **Run on: VM 230**

⟦C3⟧

| Item checked | Result |
|---|---|
| Orchestration agent tests | 6 passed |
| All tests | 34 passed |
| Processing order | correlation → AI threat analysis → defense decision |
| Defense decision rejections and exceptions in each step | propagate correctly |

# Chapter 2: Examining the API and How History Is Saved

## 2.1 The API and the Shape of the Response

> **Run on: VM 230**

⟦C4⟧

Both APIs returned an `AIAnalysisProposal` and saved only the AI's proposal in the history. If we only called the orchestration agent, we could keep the current response shape, but then the defense decision result (whether it was allowed or rejected) would not reach API users. In the original build we chose **a method that shows the defense decision result to API users, even at the cost of changing the response shape**.

> **Run on: VM 230**

⟦C5⟧

The response takes the following shape. Rather than exposing the internal Python dataclass as is, it is converted to a Pydantic schema dedicated to the API.

⟦C6⟧

> **Run on: VM 230**

⟦C7⟧

There were no existing API tests. FastAPI's startup processing (lifespan) initializes the DB and the API token store, so the tests do not run it, and authentication is also replaced.

## 2.2 The Problem with Saving History

> **Run on: VM 230**

⟦C8⟧

⟦C9⟧

The current `save_analysis()` set `action_proposals.status` and `action_approvals.decision` to `pending` (awaiting approval) whenever the recommended action was not `NO_ACTION`, **regardless of the defense decision result**. Even if the defense decision rejected IP blocking, it remained in the history as awaiting approval.

On the other hand, the table constraints had no rule that prevented `rejected` in `status` or `decision`. Without changing the tables, it can be saved in the following three ways.

| State | `action_proposals.status` | `action_approvals.decision` |
|---|---|---|
| Defense decision allows, with an action | `pending` | `pending` |
| Defense decision rejects | `rejected` | `rejected` |
| `NO_ACTION` | `not_required` | `not_required` |

## 2.3 Checking Compatibility

> **Run on: VM 230**

⟦C10⟧

# Chapter 3: Saving History and the Response Schema (Stage 1)

The implementation is split into two stages. In stage 1, we create and change the following three files and check them with tests that do not use the DB.

- New: `app/schemas/security_analysis_response.py`
- Changed: `app/services/analysis_history.py`
- New: `tests/test_analysis_history_policy.py`

> **Run on: VM 230**

⟦C11⟧

All 5 new history tests passed.

- Defense decision allows: saved as `pending`
- Defense decision rejects: saved as `rejected`
- `NO_ACTION`: saved as `not_required`
- Allowed but there is no server-created action proposal: rejected before saving
- Rejected but an executable action proposal is attached: rejected before saving

# Chapter 4: Routing the API Through the Orchestration Agent (Stage 2)

## 4.1 Kinds of Errors

> **Run on: VM 230**

⟦C12⟧

Errors are divided as follows.

| Failure | HTTP |
|---|---|
| AI analysis or evidence verification failure | 502 |
| Correlation validation failure for the input events | 422 |
| Failure to fetch from Wazuh | 502 |
| Failure to save history | 503 |

## 4.2 Changing the Two APIs

Three files change: `app/api/analysis.py`, `app/api/wazuh.py` and `tests/test_security_analysis_api.py`. The API tests call the endpoint functions directly and replace the orchestration agent, history saving and fetching from Wazuh with stand-ins.

> **Run on: VM 230**

⟦C13⟧

Of the 4 API tests, 3 passed and 1 failed. The cause was not the API implementation but the type of the test's expected value (the actual response is `tuple[UUID, ...]`; the expected value was `list[UUID]`). We keep the schema as a tuple and fix the test's expected value.

## 4.3 Fixing the Test's Expected Value

`tests/test_security_analysis_api.py` is inside a directory managed by root, so run this as root (as `aidefense` it cannot be read and stops).

> **Run on: VM 230**

⟦C14⟧

**All 43 tests passed.** The final route check stopped with the message that `/api/v1/analysis` and `/api/v1/wazuh/analyze` were missing, but that was a problem with the way of checking (4.4).

## 4.4 Checking the Registered Routes

> **Run on: VM 230**

⟦C15⟧

The API routes were registered correctly. In FastAPI 0.165.0, routes registered with `include_router()` go into an internal structure, so simply listing `app.routes` does not show them (as in Part 57).

| API | Method | Response model |
|---|---|---|
| `/api/v1/analysis` | POST | `SecurityAnalysisResponse` |
| `/api/v1/wazuh/analyze` | POST | `SecurityAnalysisResponse` |
| `/api/v1/wazuh/events` | GET | unchanged |

# Chapter 5: Integration Tests over HTTP

## 5.1 Authentication and the Test Environment

> **Run on: VM 230**

⟦C16⟧

- Authentication uses Bearer tokens; the analysis APIs need `analyze`, and fetching Wazuh events needs `read`
- Authentication failure is `401`, insufficient permission is `403`, and a failure of the authentication DB is `503`
- If `TestClient` is not used as a context manager, initialization of the production DB by the lifespan can be avoided

## 5.2 Adding and Running the Tests

Only `tests/test_security_analysis_api.py` changes.

> **Run on: VM 230**

⟦C17⟧

| Item checked | Result |
|---|---|
| No token | `401` |
| Invalid token | `401` |
| Insufficient permission | `403` |
| Normal response from `/api/v1/analysis` | passed |
| Normal response from `/api/v1/wazuh/analyze` | passed |
| All tests | **48 passed** |

# Closing Notes

In Part 72 we built the defense decision into the analysis orchestration and made the two analysis APIs return it.

| Item | Result |
|---|---|
| Orchestration agent | correlation → threat analysis → defense decision; the result includes `policy_decision` |
| History saving | records `pending`, `rejected` or `not_required` based on the defense decision |
| API | `/api/v1/analysis` and `/api/v1/wazuh/analyze` return `SecurityAnalysisResponse` |
| Tests | all 48 passed |
| Production | the service has not been restarted (it is still running the old code) |

In the next part, Part 73, we check with tests that rejected actions do not end up awaiting approval or executable.
