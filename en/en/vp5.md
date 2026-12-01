## Volumes and Parts

Because the build records are long, this manual is divided into the following four volumes. Part numbers run continuously across volumes.

| Volume | Parts | Main topics |
|---|---|---|
| Volume 1 | Parts 1–27 | Defense foundation (Wazuh, Collector, PostgreSQL, monitoring), AI Defense Manager, a search user for Wazuh, the relay API (Relay), AI analysis and its protection, checks, enabling and verifying the Wazuh Indexer audit log |
| Volume 2 | Parts 28–44 | Checking, recovering and preventing recurrence for the Collector, handling log switching and recovering missing events, monitoring with Prometheus and testing the rules, checking PostgreSQL, backups (logical, LXC, ZFS snapshots) and restore testing, the TrueNAS destination, handling failures after a reboot |
| Volume 3 | Parts 45–69 | Safe input and output for LLM analysis (allowlists, masking, approval policy), integration with the Relay, API token authentication, checking errors and logs, detecting log tampering (FSS), repairing Wazuh local rules |
| Volume 4 | Parts 70– | AI defense agents (log analysis, threat analysis, event correlation, orchestration, defense decisions, reports), approval and execution management, recovering the Wazuh Manager, monitoring with failure and recovery email notifications, daily DB backups, verification in a shadow environment (real LLM, mock execution, execution verification, authorization by principal ID, execution API, dry run, pre-production review, test hardening) |

**Volume 1**

| Part | Title |
|---|---|
| Part 1 | Building the Defense Foundation and Monitoring with Wazuh |
| Part 2 | Safely Monitoring PostgreSQL Logs and Correlation Detection |
| Part 3 | Building the Alert-Storage Collector |
| Part 4 | Auditing the Collector and Developing a Hardened Version |
| Part 5 | Deploying the Hardened Collector to Production |
| Part 6 | Verifying Data Integrity and Auditing Operations |
| Part 7 | Finishing the Collector's Fault Tolerance |
| Part 8 | Building the Integrated Monitoring Platform |
| Part 9 | Recovering from a Collector Stop and Checking Operations |
| Part 10 | Preparing the AI Defense Manager |
| Part 11 | Laying the Groundwork for the AI Defense Manager |
| Part 12 | Investigating the AI Analysis Service and Wazuh Integration |
| Part 13 | A Read-Only User for Wazuh Indexer |
| Part 14 | Building the Alert Relay API (Relay) |
| Part 15 | Passing the Relay Connection Details Safely to VM 230 |
| Part 16 | Connecting Wazuh Alerts to AI Analysis |
| Part 17 | Running the AI Defense Manager as a Service and Its Startup Order |
| Part 18 | Keeping the Analysis History in SQLite |
| Part 19 | Minimizing the Information Passed to the LLM |
| Part 20 | Fixing Confidence Scores and Protecting Stored Data |
| Part 21 | Switching SSH on VM 230 to Public-Key Authentication |
| Part 22 | Checking the Relay and Its Connection Details |
| Part 23 | Investigating Indexer Permissions and the Audit Log |
| Part 24 | Finding Out Why the Audit Log Is Not Saved |
| Part 25 | Setting Where the Audit Log Is Saved |
| Part 26 | Not Recording Request Bodies in the Audit Log |
| Part 27 | Confirming That the Audit Log Is Saved |

**Volume 2**

| Part | Title |
|---|---|
| Part 28 | Checking the Collector and Why It Stopped |
| Part 29 | Restarting the Collector Without Missing Any Events |
| Part 30 | Keeping the Collector from Stopping for the Same Reason |
| Part 31 | Why the Collector Cannot Read After Log Switching, and the Fix |
| Part 32 | Confirming an Actual Switch and Recovering Missing Events |
| Part 33 | Monitoring the Collector's State with Prometheus |
| Part 34 | Monitoring the Wazuh Platform's State with Prometheus |
| Part 35 | Testing the Alert Rules and Checking in Production |
| Part 36 | Checking PostgreSQL |
| Part 37 | Backing Up PostgreSQL and Testing a Restore |
| Part 38 | Using TrueNAS as the Backup Destination |
| Part 39 | Registering the Destination and Preparing Scheduled Backups |
| Part 40 | Completing the PostgreSQL Logical Backup |
| Part 41 | Backing Up LXC 109 and Testing an Isolated Restore |
| Part 42 | Protecting the Backups and TrueNAS Snapshots |
| Part 43 | Backup Failures After a Reboot and the Recovery |
| Part 44 | Comparing the Restored Databases with Production |

**Volume 3**

| Part | Title |
|---|---|
| Part 45 | Preparing for LLM Analysis and Repairing the Wazuh Configuration File |
| Part 46 | Classifying Alerts and Deciding Which Fields to Pass to the LLM |
| Part 47 | Examining the Existing AI Defense Manager Implementation |
| Part 48 | Narrowing the Wazuh Event Conversion to Seven Fields |
| Part 49 | Narrowing the Fields Returned by the Relay to Seven |
| Part 50 | Deploying the New Code and a Static Address for VM 230 |
| Part 51 | Verifying TLS and Authentication from VM 230 to the Relay |
| Part 52 | Fetching Real Alerts and Fixing the Relay's 502 |
| Part 53 | Checking the Flow from Analysis to Storage |
| Part 54 | Masking LLM Output and the Approval Policy |
| Part 55 | Integration Checks and Preparing for High Request Volumes |
| Part 56 | Reviewing and Designing API Authentication |
| Part 57 | Building Token Authentication for the API |
| Part 58 | Hardening Token Handling and the CLI |
| Part 59 | Putting API Authentication into Production |
| Part 60 | Keeping Error Responses and Logs from Leaking Information |
| Part 61 | Checking Logs for Secrets and Capping the Journal Size |
| Part 62 | Creating FSS Keys to Guard Against Log Tampering |
| Part 63 | Moving the FSS Verification Key to the Proxmox Host |
| Part 64 | Running and Checking FSS Sealing |
| Part 65 | Checking FSS from Another Host (VM 240) |
| Part 66 | Automating FSS Verification Every 15 Minutes |
| Part 67 | Finding the Breakage in Wazuh's Local Rules |
| Part 68 | Testing the Fixed Rules in an Isolated Environment |
| Part 69 | Putting the Fixed Rules into Production |

**Volume 4**

| Part | Title |
|---|---|
| Part 70 | Starting to Build the AI Defense Agents |
| Part 71 | Correlation, Orchestration and Defense Decision Agents |
| Part 72 | Building the Defense Decision into the Orchestrator and Connecting It to the API |
| Part 73 | Testing Rejected Actions and Passing Source IPs Through |
| Part 74 | Restarting the Stopped Wazuh Manager |
| Part 75 | Running Real Events Through AI Analysis |
| Part 76 | A Mechanism for Approving and Rejecting Action Proposals |
| Part 77 | Verifying the Approval API in Isolation and Recording Approval Reasons |
| Part 78 | Approval Integration Tests and the Execution Gateway |
| Part 79 | Connecting the Execution Gateway to the Production DB and Hardening It |
| Part 80 | Cancelling, Timing Out and Recovering Executions |
| Part 81 | The Recovery API and the recovery Scope |
| Part 82 | Auditing Token Issuance and Revocation, and Testing the CLI |
| Part 83 | Watching for Execution Timeouts on a Schedule |
| Part 84 | Checking the DB Migration and the FSS Verification Failures |
| Part 85 | Running the Full Test Suite and Checking Readiness (/ready) |
| Part 86 | Monitoring Ollama and the Relay |
| Part 87 | Monitoring History and Detecting Failure and Recovery |
| Part 88 | The Notification Outbox |
| Part 89 | Setting Up the Mail Relay Server |
| Part 90 | The Mail Sending Component and the Notification Worker |
| Part 91 | Connecting Failure Detection and the Outbox in Production |
| Part 92 | Running the Notification Worker in Production |
| Part 93 | Daily DB Backups |
| Part 94 | The Fifth Agent: SecurityReportAgent |
| Part 95 | The Mismatch Between the Running API and the Code on Disk |
| Part 96 | Building the Shadow Environment |
| Part 97 | Checking the Report over HTTP in the Shadow Environment |
| Part 98 | HTTP Tests Through the Real Orchestrator and a Diff Audit |
| Part 99 | Running a Real LLM Through the Shadow Environment |
| Part 100 | Checking the Execution Flow with a Mock Execution Adapter |
| Part 101 | Execution Verification Records (Table and Service) |
| Part 102 | The verify Scope and the Verification API |
| Part 103 | Stronger Input Checks and Common Authentication |
| Part 104 | Giving Tokens a Principal ID |
| Part 105 | Running the Verification API on Principal IDs |
| Part 106 | Giving Execution Records the Executor's Principal ID |
| Part 107 | Checking the Executor's Principal in Cancellation, the DB Wrappers and Verification |
| Part 108 | Running the Recovery and Approval APIs on Principal IDs |
| Part 109 | Recording the Principal Who Requested an Analysis in the History |
| Part 110 | Checking Production and Testing Token Management |
| Part 111 | Adding DB Constraints to the Verification Table |
| Part 112 | The Execution API |
| Part 113 | The Dry-Run Service |
| Part 114 | The Dry-Run API |
| Part 115 | Checking the Type of the Action Type |
| Part 116 | The Pre-Production Review (Execution and Verification) |
| Part 117 | Reviewing Tokens and Authentication |
| Part 118 | Returning 401 for Invalid Principal IDs |
| Part 119 | Adding Tests for Tokens and Authentication |
| Part 120 | Compatibility and Tests as the Service User |
| Part 121 | Transactions in Schema Migration (Execution and Verification) |
| Part 122 | Making DB Initialization One Transaction |
| Part 123 | Protecting Execution Gateway Operations with SAVEPOINT |
| Part 124 | Verification Records and the Notification Outbox |
| Part 125 | Time and Leases for the Notification Worker |
| Part 126 | Restoring Production Tests and Checking Notification Claiming |
| Part 127 | Moving Production-Only Tests (Dependencies and Analysis History) |
| Part 128 | Moving Production-Only Tests (Tokens, APIs and Agents) |
| Part 129 | Moving Tests for APIs with Changed Authentication |
