---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 1"
subtitle: "Part 24: Finding Out Why the Audit Log Is Not Saved"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 24 of Volume 1 of the "AI Autonomous Cyber Defense System Build Manual". In Part 23, we found that the security audit log of Wazuh Indexer (OpenSearch) is "enabled", yet no place where it is saved could be found. Here we find out why, **using reads only**, without changing any settings.

The investigation has three stages.

1. Use the administrator API to check the audit settings, indices, Data Streams and cluster settings
2. Use `javap` (a tool that disassembles Java classes) from the JDK bundled with the Indexer to read the Security plugin's code and find out how the audit log's output destination (Sink) is chosen
3. Connect to the running Indexer's JVM with `jcmd` and check which classes are loaded (read-only)

The conclusions are as follows.

- The audit log's output destination is chosen by the setting `plugins.security.audit.type`. **This setting has no default value**
- Without it, the main output destination (default Sink) is not created, and the mechanism that distributes audit messages (the router) is disabled
- When the router is disabled, **audit events are saved nowhere**, even though the audit API shows `enabled: true`
- In this environment, the output destination was not specified anywhere: not in the configuration files, the cluster settings, the startup arguments or the environment variables

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Everything is run on **security-core VM 220 (root)**.
- The administrator certificate (`admin.pem`, `admin-key.pem`) is used only to make read queries to the Indexer, and its contents are not shown.
- The output of `javap` is very long, so this book gives only the key points of the results.

# Chapter 1: Checking Through the API

## 1.1 The List of Indices

⟦C0⟧

There were no indices for the audit log, such as `auditlog6` or `auditlog6-YYYY.MM.dd`.

## 1.2 The Audit Settings

⟦C1⟧

It returned `HTTP_STATUS: 200`, but the settings are inside `config`, so this program did not show the values. Look inside `config`.

⟦C2⟧

Auditing is enabled, and `log_request_body` (recording request bodies) was `true`.

## 1.3 All Indices

⟦C3⟧

Among all 25 indices, none could be identified as belonging to the audit log.

⟦C4⟧

The Indexer's log had no records of audit initialization or errors either.

## 1.4 Every Item of the Audit Settings

⟦C5⟧

| Item | Value |
|---|---|
| Auditing overall | Enabled |
| REST and Transport auditing | Enabled |
| Categories not recorded | `AUTHENTICATED`, `GRANTED_PRIVILEGES` |
| `compliance.read_metadata_only`, `write_metadata_only` | `true` |

None of the items decides the output destination (Sink).

# Chapter 2: Reading the Security Plugin's Code

## 2.1 The Plugin Files

⟦C6⟧

A plugin is a JAR (ZIP format), so you cannot search inside it with `grep`.

⟦C7⟧

The Security plugin was `opensearch-security-2.19.6.0.jar`. `unzip` is not installed, so without adding packages, list the contents of the JAR with Python's standard library.

⟦C8⟧

The following implementations existed as output destinations for the audit log.

| Class | Output destination |
|---|---|
| `InternalOpenSearchSink` | An index inside the Indexer |
| `InternalOpenSearchDataStreamSink` | A Data Stream inside the Indexer |
| `ExternalOpenSearchSink` | An external OpenSearch |
| `Log4JSink` | A log file |
| `KafkaSink`, `WebhookSink` | Kafka, Webhook |
| `DebugSink`, `NoopSink` | For debugging / does nothing |

⟦C9⟧

The standard audit configuration (`static_audit.yml`) contained only `_readonly: []`, which did not reveal the output destination.

## 2.2 Is the Output Destination Specified in a Configuration File?

⟦C10⟧

Only the example settings file (`opensearch.yml.example`) was found.

## 2.3 javap

`javap` is not installed in the OS, but it is in the JDK bundled with the Indexer.

⟦C11⟧

## 2.4 The Code That Chooses the Output Destination (SinkProvider)

⟦C12⟧

- `plugins.security.audit.type` chooses the output destination
- `internal_opensearch` outputs to `InternalOpenSearchSink`, and `internal_opensearch_data_stream` to a Data Stream

⟦C13⟧

There were zero log lines about the output destination. Check the configuration file that is actually loaded (values are not shown).

⟦C14⟧

The configuration file is `/etc/wazuh-indexer/opensearch.yml`, and it had no `plugins.security.audit.*` settings.

## 2.5 The Setting's Default Value

Look at the part where settings are registered.

⟦C15⟧

⟦C16⟧

`plugins.security.audit.type` is registered with `Setting.simpleString()`, and **no default value is given**. Unless it is written in a configuration file, something like `internal_opensearch` is never chosen automatically.

⟦C17⟧

- If the output destination type is not specified, `createSink()` returns `null`
- `DebugSink` is not created in place of the main output destination but as a spare (fallback) for when saving fails
- If the main output destination cannot be created, an error is logged and initialization ends

# Chapter 3: Is It Set Through Another Path?

## 3.1 Data Streams

⟦C18⟧

`/_data_stream` returned `HTTP 200` with zero Data Streams (`_cat/data_streams` returned `400`, but the former shows that there are none).

## 3.2 Startup Arguments and Environment Variables

⟦C19⟧

For environment variables, only the names are shown (the values are hidden).

⟦C20⟧

Neither specified an audit output destination.

## 3.3 Cluster Settings

Search the persistent settings, transient settings and default values for anything containing `plugins.security.audit`.

⟦C21⟧

None of them specified it.

## 3.4 When the Output Destination Is null

⟦C22⟧

`createSink()` first sets the output destination to `null`, and returns as is if the type is `null`. Also check the other way of specifying it (`plugins.security.audit.endpoints`).

⟦C23⟧

There were zero.

⟦C24⟧

The initialization of `SinkProvider` is as follows.

1. If no fallback is specified, create a `DebugSink`
2. Create the main output destination (default) from `plugins.security.audit.type`
3. If the main output destination cannot be created, log an error and end initialization

⟦C25⟧

There were zero log lines about auditing.

# Chapter 4: How Events Are Distributed

## 4.1 The Audit Classes

`jar` is not installed in the OS, so use `jar` from the Indexer's JDK.

⟦C26⟧

`AuditLogImpl` receives audit events, and `AuditMessageRouter` distributes them to the output destinations.

⟦C27⟧

⟦C28⟧

Decoding the bytecode, the saving process takes the following form (rewritten in Java).

⟦C29⟧

## 4.2 The Router

⟦C30⟧

- If the main output destination is `null`, the router is disabled (`isEnabled()` is false)
- If an event arrives while it is disabled, it logs the error `#route(AuditMessage) called but message router is disabled` and stops

⟦C31⟧

`setConfig()` had the following form.

⟦C32⟧

In other words, even with `enabled: true` in the audit API, if there is no main output destination, `messageRouterEnabled` becomes false and auditing does not actually work.

## 4.3 Messages at Startup

⟦C33⟧

⟦C34⟧

There were no matching messages in either the journal or the log files.

# Chapter 5: Looking at the Running JVM

## 5.1 Startup Time

⟦C35⟧

At build time the Indexer was PID 1238 and had started at 06:56:11 on November 20, 2026 (the startup is within the period examined).

## 5.2 jcmd

`jcmd` is a tool that connects to a running JVM and obtains information. Only read commands are used here. Replace the PID with the one in your environment.

⟦C36⟧

⟦C37⟧

At build time this was OpenJDK 21.0.11. Check the loaded audit classes.

⟦C38⟧

`AuditLogImpl`, `AuditMessageRouter`, `SinkProvider`, `DebugSink`, `InternalOpenSearchSink`, `ExternalOpenSearchSink` and others were loaded. However, a class being loaded is different from an output destination actually being chosen and working.

## 5.3 JVM and Startup Settings

We look at the class inheritance.

⟦C39⟧

`AuditLogImpl` inherits from `AbstractAuditLog` in the normal way, so a class loading failure is not the cause.

We check that no audit output destination is passed in the system properties of the running JVM.

⟦C40⟧

Only `opensearch.path.conf=/etc/wazuh-indexer` and `opensearch.path.home=/usr/share/wazuh-indexer` were shown; there was no audit setting. `GC.class_histogram`, which inspects the whole heap, has a high impact (Impact: High), so we do not use it.

We check the systemd startup settings.

⟦C41⟧

The configuration directory is `/etc/wazuh-indexer` and the environment file is `/etc/default/wazuh-indexer`; neither has an effective `plugins.security.audit.type` setting (Chapter 2, 2.2). The only line found was in the example configuration file (`opensearch.yml.example`).

# Closing Notes

What Part 24 found is as follows.

| Item | Result |
|---|---|
| Audit API settings | Enabled (`log_request_body: true`) |
| `plugins.security.audit.type` | Not specified anywhere (and no default value) |
| Main output destination (default Sink) | Not created |
| Router | Disabled |
| Audit log | Considered **not to be saved** |

In the next part, we set `plugins.security.audit.type` so that the audit log is saved inside the Indexer, and stop recording request bodies.
