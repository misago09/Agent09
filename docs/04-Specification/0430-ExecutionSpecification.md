# 0430-ExecutionSpecification.md

---

# Document Metadata

| Field                 | Value                                                                                                                                                                                                                                                                        |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document              | Execution Specification                                                                                                                                                                                                                                                      |
| Document ID           | SPEC-0430                                                                                                                                                                                                                                                                    |
| Version               | 1.0.0                                                                                                                                                                                                                                                                         |
| Status                | Draft                                                                                                                                                                                                                                                                         |
| Owner                 | Agent09 Specification Team                                                                                                                                                                                                                                                    |
| Primary Domain Source | `docs/03-Domain/0330-ExecutionModel.md`                                                                                                                                                                                                                                       |
| Depends On            | `AGENTS.md`, `Agent09_Custom_GPT_Handoff.md`, `docs/04-Specification/0400-SpecificationOverview.md`, `docs/04-Specification/0410-TaskSpecification.md`, `docs/04-Specification/0420-WorkflowSpecification.md`, Architecture documents `0210`-`0290`, Domain documents `0300`-`0370` |
| Last Updated          | 2026-07-30                                                                                                                                                                                                                                                                    |

---

# 1. Purpose

This document defines implementation-ready behavioral contracts for the Agent09 Execution Domain.

It specifies:

* Execution Aggregate and Execution Attempt behavior
* identity, version, ownership, and lifecycle
* preparation, Tool resolution, dispatch, and progress
* result, evidence, Artifact, and external-state validation
* timeout, cancellation, retry, suspension, and recovery
* optimistic concurrency, leases, and idempotency
* commands, queries, Events, policies, and Ports
* persistence, outbox, inbox, restart, and worker-loss behavior
* security, classification, secrets, Human authority, and audit
* Workflow, Tool, and Artifact boundaries
* acceptance, testing, compatibility, migration, and traceability

This Specification translates `0330-ExecutionModel.md` into contracts that can be implemented without redefining Execution Domain meaning.

---

# 2. Scope

This document covers:

* creation of one Execution for one Workflow Step
* immutable association to Task, Workflow, Step, Plan, and capability
* zero or more monotonic Attempts
* prepared input snapshots
* Tool selection observations and Tool Invocation references
* dispatch identity and dispatch reconciliation
* progress and heartbeat observations
* candidate and accepted results
* failures and external-state observations
* verification and evidence
* duplicate, stale, conflicting, and late results
* retry limits, delay, backoff, and substitution
* recovery after Host restart, worker loss, process crash, and lease loss
* terminal outcome and archival
* Execution Application Service and read models

---

# 3. Non-Goals

This document does not define:

* Workflow scheduling algorithms
* Tool implementation or Tool Registration internals
* Tool Invocation internal state transitions
* concrete process or remote-worker protocol
* concrete scheduler, queue, lease, timer, or retry technology
* concrete database, ORM, Event Bus, or Artifact Store
* concrete API routes, payloads, serialization, or schemas
* exact timeout, retry, lease, retention, or page-size values
* provider SDK types or provider-specific error representations
* UI layout or deployment topology

These details belong to Tool, API, Development, Deployment, Configuration, Security, or ADR documents.

---

# 4. Upstream Traceability

## 4.1 Primary Domain Source

* `docs/03-Domain/0330-ExecutionModel.md`

## 4.2 Related Domain Sources

* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`

## 4.3 Architecture Sources

* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`

## 4.4 Specification Sources

* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/04-Specification/0420-WorkflowSpecification.md`

---

# 5. Normative Language and Terminology

`MUST`, `MUST NOT`, `SHOULD`, `SHOULD NOT`, and `MAY` have the meanings defined by `0400-SpecificationOverview.md`.

The terms Execution, Attempt, Workflow Step, Capability, Tool, Tool Invocation, candidate result, accepted result, evidence, Artifact, external operation, Unknown, recovery, lease, Human, Event, and Port preserve their Domain meanings. State names are code-formatted and case-sensitive semantic labels.

---

# 6. Execution Definition

An Execution is the durable, governed performance of one Workflow Step across one or more concrete Attempts.

An Execution MUST NOT be treated as:

* a Task, Workflow, Workflow Step, or Plan
* a Tool, Tool process, or Tool Invocation
* a queue message, worker, scheduler job, or external request
* a retry counter or provider-internal retry

The Execution Engine owns Execution and Attempt state. Other components MAY request transitions or provide observations but MUST NOT mutate that state directly.

---

# 7. Execution Aggregate Contract

The Execution Aggregate MUST own:

* Execution ID and version
* Task, Workflow, Workflow Step, Plan, and Plan-version references
* provider-neutral capability requirement
* current Execution state
* Attempt identities, numbers, states, and active Attempt reference
* prepared input references and policy snapshots
* Tool resolution observations and Tool Invocation references
* progress, timeout, cancellation, retry, and recovery records
* candidate results, validation, accepted result, and failure outcome
* external-operation references and external-state observations
* immutable transition history and correlation metadata

The Aggregate MUST NOT own:

* Workflow or Workflow Step state
* Tool Registration, Tool health, or Tool Invocation state
* worker lifecycle or scheduler queues
* Artifact content or Artifact lifecycle
* Approval state, external-system state, or repository state

It MUST store references and immutable observations where those facts affect its invariants.

---

# 8. Execution Attempt Contract

An Execution Attempt is an Entity within one Execution Aggregate and represents one concrete effort.

Each Attempt MUST have:

* stable Attempt ID
* owning Execution ID
* unique monotonic Attempt number beginning at one
* state and timestamps
* immutable prepared-input snapshot
* policy snapshot
* Tool resolution observation
* at most one primary Tool Invocation reference
* dispatch idempotency identity
* candidate result, failure, timeout, and external-operation references where applicable

A retry MUST create a new Attempt. Attempt numbers MUST NOT be reused. A terminal Attempt MUST remain immutable except for append-only late-result reconciliation evidence that does not rewrite its terminal outcome.

---

# 9. Identity and Version Contract

Every Execution ID and Attempt ID MUST be unique, opaque, assigned once, and immutable.

The Execution ID MUST remain stable across Attempts, timeout, suspension, recovery, Tool substitution, worker substitution, and archival. Replacement by Workflow decision requires a new Execution ID.

Every successful Aggregate mutation MUST increment the Execution version. Mutations include state changes, Attempt changes, material observations, result acceptance, and transition-history additions. Modifying commands MUST identify the Execution, expected version, command identity where retryable, correlation, and actor or component.

A mismatch MUST return `ExecutionVersionConflict`; no newer state may be silently overwritten.

---

# 10. Execution States

The detailed normative Execution states are:

| State                  | Category     | Required meaning                                                    |
| ---------------------- | ------------ | ------------------------------------------------------------------- |
| `Created`              | Pre-run      | Identity and Workflow binding exist; preparation has not begun      |
| `Preparing`            | Pre-run      | Inputs, authority, policies, and prerequisites are being prepared   |
| `Ready`                | Pre-run      | A new Attempt is eligible to start                                  |
| `Starting`             | Pre-run      | Attempt creation, resolution, or dispatch is active                 |
| `Running`              | Active       | One Attempt is active                                               |
| `AwaitingResult`       | Active       | Work may be complete but normalized result collection is pending    |
| `AwaitingVerification` | Active       | Candidate result or external state requires verification            |
| `RetryPending`         | Active       | A further Attempt is allowed but not yet startable                   |
| `Recovering`           | Active       | Explicit recovery or authoritative state inspection is active       |
| `Suspending`           | Active       | Safe suspension is being coordinated                                |
| `Suspended`            | Active       | Execution is durably paused                                         |
| `Cancelling`           | Active       | Cancellation is being propagated and reconciled                     |
| `Unknown`              | Active       | Required external outcome cannot currently be determined            |
| `Cancelled`            | Terminal     | Cancellation completed under policy                                 |
| `Failed`               | Terminal     | No accepted result can be produced under allowed policy             |
| `Succeeded`            | Terminal     | A validated result was explicitly accepted                          |
| `Superseded`           | Terminal     | Workflow or a replacement Execution made this Execution inapplicable |
| `Archived`             | Retention    | A terminal Execution is excluded from active views                  |

`Archived` is retention state, not deletion. Success MUST require an accepted result. `Unknown` MUST be neither success nor confirmed failure.

---

# 11. Execution Transition Contract

The following transitions are normative. All unlisted transitions MUST be rejected as `InvalidExecutionTransition`.

| From                   | Allowed targets                                                                                             |
| ---------------------- | ----------------------------------------------------------------------------------------------------------- |
| `Created`              | `Preparing`, `Cancelled`                                                                                    |
| `Preparing`            | `Ready`, `Suspended`, `Cancelling`, `Failed`                                                               |
| `Ready`                | `Starting`, `Suspended`, `Cancelling`, `Failed`                                                            |
| `Starting`             | `Running`, `RetryPending`, `Recovering`, `Unknown`, `Cancelling`, `Failed`                                  |
| `Running`              | `AwaitingResult`, `AwaitingVerification`, `RetryPending`, `Recovering`, `Unknown`, `Cancelling`, `Failed`, `Succeeded` |
| `AwaitingResult`       | `AwaitingVerification`, `RetryPending`, `Recovering`, `Unknown`, `Cancelling`, `Failed`                    |
| `AwaitingVerification` | `Succeeded`, `RetryPending`, `Recovering`, `Unknown`, `Cancelling`, `Failed`                               |
| `RetryPending`         | `Ready`, `Suspended`, `Cancelling`, `Failed`                                                               |
| `Recovering`           | `Ready`, `AwaitingVerification`, `Succeeded`, `Unknown`, `Suspended`, `Cancelling`, `Failed`               |
| `Suspending`           | `Suspended`, `Unknown`, `Failed`                                                                            |
| `Suspended`            | `Preparing`, `Ready`, `Recovering`, `Cancelling`                                                           |
| `Unknown`              | `AwaitingVerification`, `Succeeded`, `RetryPending`, `Recovering`, `Suspended`, `Cancelling`, `Failed`     |
| `Cancelling`           | `Cancelled`, `Unknown`, `Failed`                                                                            |
| `Cancelled`            | `Archived`                                                                                                  |
| `Failed`               | `Archived`                                                                                                  |
| `Succeeded`            | `Archived`                                                                                                  |
| `Superseded`           | `Archived`                                                                                                  |

`Suspending` to `Failed`, `Suspended` to `Preparing`, and `Cancelling` to `Failed` MUST be policy-controlled. `SupersedeExecution` MAY establish `Superseded` only under its explicit Domain command preconditions; this authority MUST NOT be generalized to an arbitrary transition. Active operations MUST first be stopped or classified.

Every accepted transition MUST atomically preserve prior state, new state, trigger, reason, actor, timestamp, version, correlation, causation, Attempt reference where applicable, and produced Events.

---

# 12. Execution State Invariants

The implementation MUST enforce:

1. `Created` has no Attempt or result.
2. `Ready`, `RetryPending`, and safely `Suspended` have no active Attempt.
3. `Starting`, `Running`, `AwaitingResult`, and `AwaitingVerification` identify the relevant Attempt.
4. At most one Attempt is active.
5. `RetryPending` records reason and earliest retry time where applicable.
6. `Recovering` records trigger, strategy, and evidence requirements.
7. `Cancelling` records durable cancellation intent and prohibits new Attempts.
8. `Unknown` preserves external operation identity and blocks unsafe retry.
9. `Succeeded` has one accepted result with passed required validation.
10. `Failed` has an explicit failure category and does not conceal unresolved external uncertainty.
11. Terminal state cannot return to ordinary processing.
12. Archival preserves complete required history.

---

# 13. Attempt States

The detailed normative Attempt states are:

* `Created`
* `ResolvingTool`
* `Dispatching`
* `Running`
* `AwaitingResult`
* `AwaitingVerification`
* `Cancelling`
* `Cancelled`
* `TimedOut`
* `Failed`
* `Succeeded`
* `Unknown`
* `Superseded`

The terminal Attempt states are `Cancelled`, `TimedOut`, `Failed`, `Succeeded`, `Unknown`, and `Superseded`. `Unknown` remains recoverable through Execution-level evidence processing but the historical Attempt outcome MUST NOT be rewritten.

---

# 14. Attempt Transition Contract

| From                   | Allowed targets                                                                              |
| ---------------------- | -------------------------------------------------------------------------------------------- |
| `Created`              | `ResolvingTool`, `Cancelled`, `Superseded`                                                    |
| `ResolvingTool`        | `Dispatching`, `Failed`, `Cancelling`, `Superseded`                                          |
| `Dispatching`          | `Running`, `Unknown`, `Failed`, `Cancelling`, `Superseded`                                   |
| `Running`              | `AwaitingResult`, `AwaitingVerification`, `Succeeded`, `TimedOut`, `Unknown`, `Cancelling`, `Failed`, `Superseded` |
| `AwaitingResult`       | `AwaitingVerification`, `Succeeded`, `TimedOut`, `Unknown`, `Cancelling`, `Failed`, `Superseded` |
| `AwaitingVerification` | `Succeeded`, `Unknown`, `Cancelling`, `Failed`, `Superseded`                                 |
| `Cancelling`           | `Cancelled`, `Unknown`, `Failed`                                                             |

All other Attempt transitions MUST be rejected. `Superseded` is permitted only as part of an authorized Execution supersession or reconciliation that establishes the Attempt is obsolete; it MUST NOT conceal an unresolved side effect.

## 14.1 AwaitingResult Gap Resolution

`0330-ExecutionModel.md` defines Attempt `AwaitingResult` but omits its outgoing arrows from the Attempt diagram. This Specification resolves only the implementation gap needed to make the defined state operable.

An Attempt in `AwaitingResult` MAY transition only according to observed evidence:

* to `AwaitingVerification` when a candidate result exists and verification is required
* to `Succeeded` when a candidate result is valid and no further verification is required
* to `Failed` when definitive failure or invalid output is observed
* to `Cancelling` when authorized cancellation is requested
* to `TimedOut` when its applicable deadline expires
* to `Unknown` when the external outcome cannot be determined
* to `Superseded` only under the restricted supersession rule

No elapsed time, missing message, worker disappearance, or process absence alone grants authority to select success or failure. Retry and recovery are Execution outcomes after the Attempt receives an evidence-supported terminal classification; an Attempt MUST NOT transition directly to an undefined retry or recovery state.

---

# 15. Architecture Compatibility Mapping

`docs/02-architecture/0240-StateModel.md` uses an older coarse Execution and Attempt vocabulary. Because this document is the designated detailed counterpart of `0330-ExecutionModel.md`, the detailed states in Sections 10 and 13 are normative for implementation.

The coarse Architecture states MUST be treated only as compatibility projections:

| Coarse Architecture Execution state | Detailed normative projection                                                                                  |
| ----------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `Created`                           | `Created`                                                                                                      |
| `Queued`                            | `Created`, `Ready`, or `RetryPending`, according to actual stored state                                        |
| `Preparing`                         | `Preparing`, `Starting`                                                                                        |
| `Running`                           | `Running`, `AwaitingResult`, `AwaitingVerification`, `Recovering`, `Suspending`, `Suspended`, `Cancelling`, `Unknown` |
| `WaitingForRetry`                   | `RetryPending`                                                                                                 |
| `Succeeded`                         | `Succeeded`                                                                                                    |
| `Failed`                            | `Failed`                                                                                                       |
| `Cancelled`                         | `Cancelled`                                                                                                    |
| `TimedOut`                          | Projection of a terminal timed-out Attempt; the detailed Execution remains `RetryPending`, `Recovering`, `Unknown`, or `Failed` |
| `Rejected`                          | Preparation or authorization outcome projected from `Failed` or Workflow coordination; not a detailed Execution state |
| `Abandoned`                         | `Superseded`                                                                                                   |

| Coarse Architecture Attempt state | Detailed normative projection                                  |
| --------------------------------- | -------------------------------------------------------------- |
| `Created`                         | `Created`                                                      |
| `Starting`                        | `ResolvingTool`, `Dispatching`                                 |
| `Running`                         | `Running`, `AwaitingResult`, `AwaitingVerification`, `Cancelling` |
| `Succeeded`                       | `Succeeded`                                                    |
| `Failed`                          | `Failed`, or `Unknown` only when explicitly labeled uncertain |
| `Cancelled`                       | `Cancelled`                                                    |
| `TimedOut`                        | `TimedOut`                                                     |
| `Rejected`                        | Pre-dispatch `Failed` with policy or authorization category    |

Projection MUST NOT discard the detailed state from authoritative storage, Events, audit, or recovery inputs. Mapping grants no additional transition authority and MUST NOT be used to infer a reverse transition. Consumers requiring detail MUST use the normative state.

The inconsistency requires a future upstream documentation correction or ADR. Compatibility semantics in this section MUST remain until that correction or ADR defines migration and consumer impact; they MUST NOT be removed merely because an implementation uses the detailed vocabulary.

---

# 16. Execution Application Service

The Execution Application Service MUST:

1. identify and authorize the caller or producer
2. validate structure, classification, project, repository, and capability scope
3. load the authoritative Aggregate and expected policy inputs
4. obtain or validate ownership where coordination requires a lease
5. invoke one Domain command
6. persist Aggregate changes and outbox records atomically
7. invoke Integration Ports outside the Aggregate transaction
8. reconcile partial external outcomes through explicit commands
9. record required audit evidence
10. preserve correlation, causation, command identity, and external operation identity
11. normalize Infrastructure and provider failures

It MUST NOT mutate Aggregate fields directly, invoke a Tool implementation directly, treat an Event as authority, accept unvalidated Tool output, retry an uncertain non-idempotent operation, or conceal concurrency conflicts.

---

# 17. Common Command Contract

Every modifying command MUST provide or resolve:

* command identity and target Execution ID
* expected Execution version, except initial creation
* actor or trusted component identity
* correlation and causation
* classification and project scope
* timestamp from an abstract clock where time is material
* evidence and reason appropriate to the transition

Authorization, structural validation, idempotency lookup, current-state validation, and expected-version validation MUST precede protected mutation. A rejected command MUST produce no successful mutation or success Event.

---

# 18. Creation and Preparation Commands

## 18.1 CreateExecution

Requirement ID: `SPEC-0430-CMD-001`.

The command MUST require Task ID, Workflow ID, Workflow Step ID, Plan ID and version, capability requirement, timeout and retry policy references, input references, classification, idempotency key, and correlation. It MUST validate Step eligibility through an authoritative observation, uniqueness, scope, authority, and secret exclusion.

Success MUST create versioned state in `Created`, emit `ExecutionCreated`, and atomically persist its outbox record. An identical duplicate MUST return the prior result; a conflicting duplicate MUST return `ExecutionIdempotencyConflict`.

## 18.2 PrepareExecution

Requirement ID: `SPEC-0430-CMD-002`.

From `Created`, or another preparation-eligible state expressly allowed by the transition contract, this command MUST enter or record `Preparing`, validate inputs, Artifacts, repository and path scope, authority, approval, capability, platform, timeout, idempotency, classification, and cancellation, and preserve the preparation policy version.

It MAY result in `Ready`, `Suspended`, `Cancelling`, or `Failed` according to explicit evidence and policy. Waiting for approval or input is coordinated through Workflow; Execution MUST NOT invent a Workflow waiting state.

## 18.3 MarkExecutionReady

Requirement ID: `SPEC-0430-CMD-003`.

This command MUST require a successful current preparation decision, immutable prepared input, valid approval where required, no active Attempt, no cancellation, and safe external state. Success MUST transition to `Ready` and emit `ExecutionMarkedReady`.

---

# 19. Attempt Start and Dispatch Commands

## 19.1 StartExecutionAttempt

Requirement ID: `SPEC-0430-CMD-004`.

The command MUST require `Ready`, no active Attempt, elapsed retry delay, available retry budget, valid authority and approval, safe external state, and a valid ownership or dispatch claim. It MUST create one new Attempt, assign the next number, freeze prepared input and policy snapshots, create a unique dispatch key, transition Execution to `Starting`, and emit `ExecutionAttemptCreated`.

## 19.2 RecordToolResolution

Requirement ID: `SPEC-0430-CMD-005`.

The command MUST validate Attempt ownership, capability and version compatibility, Tool and extension identity, Tool and worker trust, authorization, health freshness, and non-staleness. It MUST preserve Tool ID and version, capability version, worker, trust, health, rationale, and observed time, and emit `ExecutionToolResolved`.

The observation MUST NOT transfer Tool state ownership to Execution.

## 19.3 AttachToolInvocation

Requirement ID: `SPEC-0430-CMD-006`.

The command MUST require a dispatching Attempt, matching Tool Invocation and dispatch identities, no conflicting primary invocation, and verified capability and classification. An identical attachment MUST be idempotent. A conflicting attachment MUST enter reconciliation and MUST NOT be selected silently.

Success MUST store the reference, move Attempt and Execution to `Running` as applicable, and emit `ExecutionToolInvocationAttached`.

## 19.4 RecordAttemptStarted

Requirement ID: `SPEC-0430-CMD-007`.

The command MUST correlate Attempt, Tool Invocation, worker, observed start, and external operation reference. It MUST reject stale or mismatched starts, tolerate an identical duplicate, and emit `ExecutionAttemptStarted`. A start observation MUST NOT create a second invocation.

## 19.5 Dispatch Coordination

The Application Service MUST persist Attempt identity and dispatch intent before external dispatch. It MUST call the Tool Invocation Port with the same dispatch idempotency identity on safe retransmission. A lost response MUST trigger status lookup or recovery before a new dispatch is considered.

---

# 20. Progress and Result Collection Commands

## 20.1 RecordAttemptProgress

Requirement ID: `SPEC-0430-CMD-008`.

Progress MUST be bounded, classification-safe, correlated to Attempt and Tool Invocation, and observational. Identical or stale progress MAY be acknowledged or ignored without a state transition. Progress MUST NOT prove completion, extend a deadline silently, contain secrets, or rewrite terminal state.

## 20.2 MarkExecutionAwaitingResult

Requirement ID: `SPEC-0430-CMD-009`.

This command MUST require evidence that active work or invocation completion has been observed while normalized result, output parsing, Artifact registration, or result transport remains incomplete. It MUST preserve active Attempt and external operation references, transition both applicable states to `AwaitingResult`, and emit `ExecutionAwaitingResult`.

## 20.3 RecordAttemptResult

Requirement ID: `SPEC-0430-CMD-010`.

The command MUST validate Attempt and Invocation identity, candidate-result structure, capability, timestamps, Artifact references, external references, classification, duplicate status, lateness, and cancellation or supersession state. Tool output MUST be treated as untrusted.

It MUST preserve an immutable candidate result and choose only an evidence-supported outcome: await verification, acceptability evaluation, terminal failure, timeout reconciliation, recovery, Unknown, cancellation reconciliation, or historical late-result handling. It MUST NOT directly overwrite an accepted result.

## 20.4 MarkExecutionAwaitingVerification

Requirement ID: `SPEC-0430-CMD-011`.

The command MUST require a preserved candidate result or an explicit external-state verification target, identify verification method and required evidence, transition applicable Execution and Attempt state to `AwaitingVerification`, and emit `ExecutionAwaitingVerification`.

---

# 21. Verification and Acceptance Commands

## 21.1 RecordVerificationResult

Requirement ID: `SPEC-0430-CMD-012`.

The command MUST record Verification ID, method, target, expected and observed state, evidence references, verifier identity, timestamp, classification, result, and policy version. It MUST validate evidence integrity and freshness.

Allowed decisions are Valid, Invalid, Incomplete, RequiresExternalVerification, RequiresHumanReview, and Unknown. Resulting processing MAY accept, retry, recover, remain awaiting verification, become Unknown, or fail only through the corresponding existing outcome command and transition.

## 21.2 AcceptExecutionResult

Requirement ID: `SPEC-0430-CMD-013`.

Acceptance MUST require a candidate result belonging to the Execution and selected Attempt, passed required validation, existing and integrity-validated required Artifacts, confirmed required external state, compatible capability and classification, cancellation-policy permission, no unresolved required uncertainty, and no accepted-result conflict.

Success MUST persist one accepted result, mark the Attempt `Succeeded`, transition Execution to `Succeeded`, and emit `ExecutionAttemptSucceeded` and `ExecutionSucceeded` as applicable. Acceptance overrides MUST require Human authority and audit but MUST NOT waive mandatory integrity, classification, or confirmed-external-state requirements.

---

# 22. Failure, Timeout, and Retry Commands

## 22.1 RecordAttemptFailure

Requirement ID: `SPEC-0430-CMD-014`.

The command MUST normalize category, summary, detail reference, retryability observation, external-state classification, time, Tool, Invocation, worker, provider or process diagnostic references, evidence, and policy version. It MUST mark the Attempt `Failed` only when failure is supported and MUST preserve Unknown separately.

## 22.2 RecordAttemptTimeout

Requirement ID: `SPEC-0430-CMD-015`.

The command MUST require an active Attempt, an expired applicable deadline from the abstract clock, and no prior timeout record. It MUST atomically record timeout and mark the Attempt `TimedOut` once. It MAY request Tool cancellation outside the transaction.

Execution MUST transition only to `RetryPending`, `Recovering`, `Unknown`, or `Failed` according to idempotency, external-state evidence, and policy. Timeout MUST NOT prove that an external side effect failed.

## 22.3 ScheduleExecutionRetry

Requirement ID: `SPEC-0430-CMD-016`.

The command MUST require a terminal prior Attempt, no active Attempt, no cancellation, remaining retry budget, valid authority and approval, and external state safe enough for retry. It MUST record decision, reason, policy version, next Attempt number, and earliest retry time, transition to `RetryPending`, and emit `ExecutionRetryScheduled`.

The scheduler MAY wake the Execution after the due time but MUST issue an explicit command; elapsed time alone MUST NOT mutate Domain state.

---

# 23. Recovery and External-State Commands

## 23.1 StartExecutionRecovery

Requirement ID: `SPEC-0430-REC-001` and `SPEC-0430-CMD-017`.

The command MUST require a recorded trigger, selected strategy, evidence requirements, authority, approval where required, and expected version. It MUST create an immutable recovery record, transition to `Recovering`, and emit `ExecutionRecoveryStarted`.

## 23.2 RecordExternalState

Requirement ID: `SPEC-0430-REC-002` and `SPEC-0430-CMD-018`.

The command MUST record authoritative source, external operation identity, method, expected state, observed state, evidence, observation time, actor or component, classification, and result. Allowed classifications are `NotApplicable`, `NotStarted`, `InProgress`, `ConfirmedSucceeded`, `ConfirmedFailed`, `Inconsistent`, and `Unknown`.

It MAY cause an existing allowed transition to `Ready`, `AwaitingVerification`, `Succeeded`, `RetryPending`, `Unknown`, `Suspended`, `Cancelling`, or `Failed` only when the corresponding evidence and policy permit.

## 23.3 MarkExecutionUnknown

Requirement ID: `SPEC-0430-REC-003` and `SPEC-0430-CMD-019`.

The command MUST require evidence that a required external outcome cannot be determined and MUST preserve request and operation identity, idempotency classification, observations, and recommended recovery. It MUST mark the relevant Attempt `Unknown` where applicable, transition Execution to `Unknown`, block unsafe retry, and emit `ExecutionStateBecameUnknown`.

## 23.4 Recovery Completion Producer Ambiguity

`0330-ExecutionModel.md` lists `ExecutionRecoveryCompleted` but defines no `CompleteExecutionRecovery` command. This Specification MUST NOT invent silent completion authority.

Recovery completion MUST be recorded through `RecordExternalState`, `RecordVerificationResult`, or another existing outcome command according to the evidence obtained. `ExecutionRecoveryCompleted` MAY be emitted atomically by the successful handling of one of those commands when a previously open recovery record receives an explicit terminal recovery result. Its payload MUST identify Recovery ID, strategy, evidence, result, resulting Execution state, and producer command.

Adding a standalone `CompleteExecutionRecovery` command requires an upstream Domain change to `0330-ExecutionModel.md`, followed by Specification versioning. Until then, adapters and Application Services MUST NOT expose such a command as Domain authority.

---

# 24. Suspension, Cancellation, and Terminal Commands

## 24.1 SuspendExecution

Requirement ID: `SPEC-0430-CMD-020`.

Suspension MUST record actor, reason, prior state, active Attempt and Invocation, external operation reference, requested duration where known, and safe-resume conditions. Active work MUST first enter `Suspending` when coordination is required. The implementation MUST not declare `Suspended` until work is paused, safely detached, terminally classified, or explicitly uncertain.

## 24.2 ResumeExecution

Requirement ID: `SPEC-0430-CMD-021`.

Resume MUST revalidate input and Artifact validity, capability, Tool and worker availability, authorization, approval, classification, timeout, retry policy, cancellation, and external state. It MAY transition to `Preparing`, `Ready`, or `Recovering` only as allowed. It MUST NOT restart a terminal Attempt.

## 24.3 RequestExecutionCancellation

Requirement ID: `SPEC-0430-CMD-022`.

The command MUST require authorized actor or cause, reason, scope, force policy, idempotency identity, and expected version. It MUST durably store cancellation intent before propagation, prohibit new Attempts, transition to `Cancelling` where coordination is needed, and emit `ExecutionCancellationRequested`.

Tool cancellation MUST be requested through the Tool Invocation Port. Cancellation MUST NOT imply rollback or external failure.

## 24.4 CompleteExecutionCancellation

Requirement ID: `SPEC-0430-CMD-023`.

The command MUST validate Tool cancellation outcome, Attempt state, external side effects, partial Artifacts, cleanup, timeout, and unresolved uncertainty. It MAY transition to `Cancelled`, remain `Cancelling`, become `Unknown`, or become policy-controlled `Failed`. Success MUST emit `ExecutionAttemptCancelled` where applicable and `ExecutionCancelled`.

## 24.5 FailExecution

Requirement ID: `SPEC-0430-CMD-024`.

The command MUST require a terminal-failure policy decision, evidence, no accepted result, exhausted or prohibited retry and recovery, and no uncertainty being silently converted. It MUST preserve failure and Attempt history, transition to `Failed`, and emit `ExecutionFailed`.

## 24.6 SupersedeExecution

Requirement ID: `SPEC-0430-CMD-025`.

The command MUST require a replacement or Workflow supersession reference, classify or stop active operations, preserve external effects, and validate reuse of any evidence. It MUST mark applicable nonterminal Attempt `Superseded`, transition Execution to `Superseded`, preserve replacement reference, and emit `ExecutionSuperseded`.

## 24.7 ArchiveExecution

Requirement ID: `SPEC-0430-CMD-026`.

Archival MUST require a terminal Execution, no unresolved active operation, retention eligibility, and authority where required. It MUST preserve outcome, Attempts, Invocations, Artifacts, verification, recovery, audit, and transitions; move to `Archived`; exclude the Execution from active views by default; and emit `ExecutionArchived`.

---

# 25. Prepared Input Contract

Prepared input MUST be immutable for an Attempt and MAY contain references to repository, branch, working directory, source Artifacts, Context Package, normalized request, arguments, acceptance criteria, timeout, classification, authorization, and approval.

Before dispatch the implementation MUST:

* canonicalize and scope paths
* validate reference existence, version, integrity, and classification
* exclude provider SDK objects and plaintext secrets
* freeze material values or stable versioned references
* classify idempotency and external side effects

A material input change MUST create a new Attempt or, when capability or Workflow intent changes materially, a new Execution or Workflow decision.

---

# 26. Dispatch and Idempotency Contract

Every dispatch MUST have a key scoped to one Execution, Attempt, Tool Invocation, capability, and target scope. The key MUST NOT be reused for another Attempt.

Requirement ID: `SPEC-0430-POL-001`.

The dispatch policy MUST produce one of: DispatchNew, ReturnExistingInvocation, OperationStillRunning, ReconcileUnknownDispatch, RejectConflict, or Deny. An identical duplicate SHOULD locate or return the existing invocation. A duplicate with materially different input MUST be rejected.

An idempotency key does not make a non-idempotent capability safe. Host restart and response loss MUST use dispatch identity to locate prior work before redispatch.

---

# 27. Result, Evidence, and Artifact Validation

Candidate results MUST be immutable, classified, bounded, provider-neutral, and associated with one Attempt and Tool Invocation. Large or binary content MUST use Artifact references.

Validation MUST consider:

* identity, capability, schema, required fields, status, and output bounds
* Artifact existence, ownership, media type, size, content hash, integrity, and classification
* external reference identity and authoritative external state
* file syntax, build or test result, commit or branch state, and comparison thresholds where required
* stale, duplicate, late, cancelled, timed-out, superseded, and conflicting status
* forbidden content, secret leakage, and unsupported claims
* required Human review or acceptance

An Artifact reference alone MUST NOT prove that content exists or is valid. The Artifact Aggregate owns identity, content hash, location, media type, classification, integrity, and retention. Execution stores references and validation records only.

---

# 28. Late and Duplicate Results

Requirement ID: `SPEC-0430-POL-002`.

Result reconciliation MUST classify delivery as identical, semantically equivalent, stale, late, or conflicting using Execution, Attempt, Invocation, dispatch, result identity, content hash, timestamps, and current version.

Allowed decisions are AcknowledgePriorResult, AcceptCurrentResult, UseAsVerificationEvidence, PreserveHistorical, IgnoreAsStale, MarkConflict, RequireHumanReview, and TriggerCompensation.

An identical duplicate MUST NOT create another transition. A stale or late result MUST remain traceable. A conflicting result MUST NOT replace the accepted result. A result after timeout, cancellation, retry, Unknown, supersession, or recovery MUST be reconciled explicitly before any state effect.

---

# 29. Timeout Contract

Timeout MAY govern preparation, Tool resolution, dispatch, invocation, result collection, verification, cancellation, and recovery. Each timeout MUST define type, owner, start, deadline, policy version, grace period, and expiry action using an abstract clock.

Requirement ID: `SPEC-0430-POL-003`.

Timeout policy MUST evaluate current state, applicable deadline, heartbeat and progress observations, idempotency, cancellation support, external operation, and verification capability. Heartbeat absence MAY trigger inspection but MUST NOT alone prove failure.

Late results remain valid reconciliation inputs. Exact timer implementation and durations remain Configuration or Infrastructure concerns.

---

# 30. Cancellation Contract

Requirement ID: `SPEC-0430-POL-004`.

Cancellation policy MUST evaluate current state, initiator authority, Tool support level, active side effect, external-state certainty, cleanup, force permission, timeout, and compensation requirement. Decisions MAY include CancelBeforeDispatch, PropagateCancellation, AwaitCompletion, VerifyExternalState, Unsupported, Unknown, HumanReview, or policy-controlled Fail.

Cancellation intent MUST survive restart. Unsupported or best-effort cancellation MUST remain visible. Partial Artifacts and external effects MUST be retained according to policy. Human cancellation MUST NOT be overridden by AI or ordinary retry logic.

---

# 31. Retry Contract

Requirement ID: `SPEC-0430-POL-005`.

Retry policy MUST evaluate failure category, Attempt count, effective maximum, idempotency, external state, Tool and worker health, timeout, cancellation, approval, authorization, Task and Workflow constraints, alternatives, and delay.

Decisions are RetrySameTool, RetryAlternativeTool, RetryAlternativeWorker, VerifyExternalState, Recover, AwaitApproval, AwaitInput, Replan, Fail, and HumanReview.

The most restrictive applicable retry limit MUST apply unless an explicit authorized policy says otherwise. Retry delay and policy version MUST be durable. A new Tool or worker MUST satisfy the same capability, trust, scope, and classification semantics. A material capability change requires Workflow replanning.

---

# 32. Recovery Contract

Requirement ID: `SPEC-0430-POL-006`.

Recovery policy MUST evaluate trigger, current detailed state, active Attempt, Invocation and dispatch identity, external operation, idempotency, worker and Tool observations, persisted result and outbox state, cancellation, approval, evidence, and Human authority.

Allowed strategies are AttachExistingInvocation, InspectExternalState, ResumeInvocation, CancelAndRetry, RepairInput, RestoreWorkspace, SelectAlternativeTool, SelectAlternativeWorker, ValidateLateResult, Compensate, Suspend, RequestHumanReview, and Fail.

Recovery MUST preserve history, inspect external state before unsafe retry, avoid knowingly creating duplicate invocation, validate its result, and leave unresolved uncertainty visible. Compensation SHOULD be a separate approved Workflow Step and Execution unless the capability contract explicitly guarantees atomic cleanup.

---

# 33. Unknown External State

Requirement ID: `SPEC-0430-REC-004`.

Unknown MUST be recorded when evidence cannot determine whether a required external side effect completed. Common causes include response loss after submission, Host or Tool crash after a side effect, worker loss, external timeout, incomplete logs, and unavailable authoritative systems.

While Unknown:

* success and confirmed failure MUST NOT be reported
* request, dispatch, Invocation, and external operation identities MUST be preserved
* non-idempotent or unclassified work MUST NOT be retried blindly
* authoritative inspection SHOULD be attempted
* all observations and contradictions MUST be retained
* Workflow MUST be able to observe the uncertainty
* Human review MUST be requested when policy requires or inspection cannot resolve it

Unknown resolution MUST use an explicit existing command and an allowed transition.

---

# 34. Host Restart Recovery

Requirement ID: `SPEC-0430-REC-005`.

On startup the Execution recovery coordinator MUST discover nonterminal Executions through an authoritative Repository query, acquire ownership where required, and inspect detailed state, active Attempt, Invocation, dispatch key, worker, external operation, retry schedule, cancellation intent, lease, last transition, shutdown record, inbox, and outbox.

State-specific behavior MUST be:

* `Starting`: determine whether invocation already exists before dispatch
* `Running`: query Tool Invocation, worker, or authoritative external operation
* `AwaitingResult`: resume collection or inspect external state
* `AwaitingVerification`: resume idempotent verification
* `RetryPending`: re-evaluate due time, policy, approval, and cancellation
* `Recovering`: resume recorded strategy without inventing a new one
* `Suspending` or `Suspended`: preserve pause and classify active operation
* `Cancelling`: resume cancellation and side-effect inspection
* `Unknown`: attempt authoritative verification or request Human review

Restart MUST NOT imply failure, cancellation, or safe retry. Recovery outcomes MUST be committed through commands with optimistic concurrency.

---

# 35. Worker Loss and Process Crash Recovery

Requirement ID: `SPEC-0430-REC-006`.

Worker disconnect or heartbeat expiry MUST be recorded as an observation, not a terminal result. The coordinator MUST query Invocation or external-operation status where possible, preserve worker and operation identity, and decide whether to wait, recover, become Unknown, or classify definitive failure.

A process disappearance MUST NOT prove that a file, commit, push, publication, or other side effect failed. Orphan process, partial Artifact, workspace, repository, and external-system state MUST be inspected. Worker substitution MUST be prohibited when desktop session state, workspace locality, authorization, or non-idempotent uncertainty makes substitution unsafe.

---

# 36. Optimistic Concurrency and Races

The implementation MUST safely handle:

* two coordinators creating the same Attempt number
* cancellation during Tool resolution or dispatch
* timeout racing with success
* retry scheduling racing with late result
* duplicate or conflicting worker results
* Host recovery racing with original owner
* verification succeeding after supersession
* recovery racing with Tool completion
* two result-acceptance commands
* lease loss during dispatch

Unique Attempt number, one-active-Attempt, primary Invocation uniqueness, accepted-result uniqueness, expected version, dispatch key, lease fencing where used, inbox deduplication, and atomic persistence MUST prevent duplicate business effects. After a conflict, stale decisions MUST be re-evaluated; blind retry is prohibited.

---

# 37. Lease Contract

Requirement ID: `SPEC-0430-REP-002`.

An ownership lease MAY contain Execution ID, owner instance, lease ID or fencing identity, acquisition, expiration, and renewal. A dispatch lease MAY additionally bind Attempt and dispatch identity.

Only the current owner MAY coordinate new dispatch or mutable recovery work. Lease loss MUST stop new mutations and dispatch by that owner, but MUST NOT imply active Tool work stopped. A new owner MUST load authoritative state and recover before acting. Domain state remains authoritative; lease state MUST NOT overwrite Aggregate version checks.

Lease operations MUST support acquire, renew, release, inspect, conflict, and expiration outcomes without prescribing a lease technology.

---

# 38. Execution Policies

## 38.1 Preparation Policy

Requirement ID: `SPEC-0430-POL-007`.

The policy MUST evaluate input, Artifact, authority, approval, capability, platform, timeout, idempotency, classification, and cancellation. Decisions are Ready, Invalid, AwaitingApprovalThroughWorkflow, BlockedThroughWorkflow, Suspended, or Failed, with reason codes and policy version.

## 38.2 Attempt Start Policy

Requirement ID: `SPEC-0430-POL-008`.

The policy MUST evaluate state, active Attempt, retry timing and limit, external state, authority, approval, Tool availability observation, cancellation, and ownership. Missing safety facts MUST deny start.

## 38.3 Result Validation Policy

Requirement ID: `SPEC-0430-POL-009`.

The policy MUST evaluate capability result contract, Artifact requirements, external references, integrity, acceptance inputs, classification, warnings, freshness, and verification need. It MUST return Valid, Invalid, Incomplete, RequiresExternalVerification, RequiresHumanReview, or Unknown.

## 38.4 Result Acceptance Policy

Requirement ID: `SPEC-0430-POL-010`.

The policy MUST return Accept, Reject, AwaitVerification, Retry, Recover, Unknown, or HumanReview with rationale and version. It MUST default to non-acceptance when mandatory facts are absent.

## 38.5 Authorization Policy

Requirement ID: `SPEC-0430-POL-011`.

Authorization MUST evaluate actor, project, Task, Workflow, repository, branch, path, capability, Tool, worker, network, classification, approval, purpose, trust, and operation. It MUST deny by default.

All policies MUST be deterministic for identical input facts, provider-neutral, versioned, I/O-free during Domain evaluation, rationale-producing, and subordinate to security and Human authority.

---

# 39. Execution Repository Port

Requirement ID: `SPEC-0430-REP-001`.

The logical Repository MUST support:

* create and load Execution by ID
* save with expected version
* query existence and load archived state
* preserve Attempts, transitions, results, failures, verification, and recovery
* discover active, retry-due, recovering, Unknown, cancelling, and other nonterminal Executions
* coordinate outbox persistence
* preserve classification and version compatibility

Load outcomes MUST include Found, NotFound, Archived, DeletedTombstone, AccessDenied, StorageUnavailable, CorruptedState, and UnsupportedVersion. A partial or corrupted Aggregate MUST NOT be returned as valid.

Save input MUST include complete updated Aggregate, expected version, pending Events, correlation, classification, and transaction context. Outcomes MUST include Saved, VersionConflict, DuplicateIdentity, ConstraintViolation, StorageUnavailable, and TransactionFailed.

---

# 40. Integration Ports

## 40.1 Tool Invocation Port

Requirement ID: `SPEC-0430-REP-003`.

The Port MUST support provider-neutral capability resolution, idempotent dispatch, status lookup, progress or result observation, cancellation, and existing-invocation attachment. Responses MUST expose stable Tool, Invocation, worker, external-operation, classification, timing, and normalized outcome information. Unknown transport outcome MUST remain explicit.

## 40.2 Artifact Port

Requirement ID: `SPEC-0430-REP-004`.

The Port MUST support authorized metadata lookup, existence and integrity verification, registration observation, content access by reference where authorized, and classification-safe failure. Execution MUST NOT mutate Artifact lifecycle directly.

## 40.3 External-State Verification Port

Requirement ID: `SPEC-0430-REP-005`.

The Port MUST inspect an identified authoritative target and return observed state, evidence references, observation time, verifier identity, and certainty. It MUST NOT report success based only on a lost request's local dispatch record.

## 40.4 Supporting Ports

Requirement ID: `SPEC-0430-REP-006`.

The Application Layer MAY depend on provider-neutral Ports for approval observation, authorization, secret-reference resolution, abstract time, identity, audit, Event publication, scheduler wake-up, and remote worker status. Provider-specific types MUST remain inside adapters.

---

# 41. Query Contracts

Baseline queries are GetExecution, GetExecutionState, GetExecutionHistory, GetExecutionAttempts, GetActiveAttempt, GetExecutionInput, GetToolResolutionHistory, GetToolInvocationReferences, GetExecutionProgress, GetExecutionResult, GetExecutionFailure, GetExecutionVerification, GetExecutionExternalState, GetRetryPendingExecutions, GetRecoveringExecutions, GetUnknownExecutions, GetExecutionsByWorkflowStep, GetExecutionsByWorkflow, and GetExecutionsByTask.

Queries MUST NOT mutate state. Sensitive queries MUST authorize every returned item and apply classification filtering. Collections MUST use stable ordering and bounded pagination. Eventually consistent results MUST report freshness and projection lag.

## 41.1 GetExecution

Requirement ID: `SPEC-0430-QRY-001`.

The result MAY include identity and associations, detailed state, version, capability, current Attempt, policy references, cancellation, retry, recovery, external-state, result, failure, Artifact, and freshness summaries. Authoritative current state SHOULD be transactionally current Aggregate state.

## 41.2 GetExecutionAttempts

Requirement ID: `SPEC-0430-QRY-002`.

The result MUST order Attempts by Attempt number and MAY include state, timestamps, Tool and Invocation references, timeout, failure, candidate result, external state, and reconciliation summary. Historical Attempt records MUST not be projected as mutable.

## 41.3 GetExecutionHistory

Requirement ID: `SPEC-0430-QRY-003`.

History MUST provide prior and resulting state, command or trigger, actor, reason, timestamp, Execution version, Attempt, Event, correlation, and classification-safe evidence references. It MUST exclude secrets and unrestricted provider diagnostics.

## 41.4 GetRecoverableExecutions

Requirement ID: `SPEC-0430-QRY-004`.

Operational recovery queries MUST support detailed-state, due-time, ownership, project, worker, and bounded age filters. Results are discovery candidates only; each Execution MUST be authoritatively loaded and policy-re-evaluated before mutation.

## 41.5 GetExecutionResult and Evidence

Requirement ID: `SPEC-0430-QRY-005`.

The projection MUST distinguish candidate from accepted result, identify accepted Attempt, validation and verification status, Artifact and external references, classification, and evidence freshness. It MUST NOT describe a candidate or Tool success as accepted Execution success.

---

# 42. Read Models

Read models MAY include Execution Summary, Execution Detail, Attempt Timeline, Active Invocation View, Retry View, Recovery View, External-State View, Verification View, Artifact View, Failure Summary, Worker View, cancellation view, and archived view.

Read models are derived and non-authoritative. They MUST preserve detailed normative states, source position, projection version, freshness, classification, and authorization. A coarse architecture-state field MAY be added only as the compatibility projection defined in Section 15 and MUST be labeled non-authoritative.

---

# 43. Execution Event Family

The Event family is:

* ExecutionCreated
* ExecutionPreparationStarted
* ExecutionPrepared
* ExecutionPreparationFailed
* ExecutionMarkedReady
* ExecutionAttemptCreated
* ExecutionToolResolved
* ExecutionToolInvocationAttached
* ExecutionAttemptStarted
* ExecutionAttemptProgressed
* ExecutionAwaitingResult
* ExecutionAwaitingVerification
* ExecutionAttemptTimedOut
* ExecutionAttemptFailed
* ExecutionAttemptCancelled
* ExecutionAttemptSucceeded
* ExecutionRetryScheduled
* ExecutionRecoveryStarted
* ExecutionRecoveryCompleted
* ExecutionExternalStateObserved
* ExecutionStateBecameUnknown
* ExecutionCancellationRequested
* ExecutionCancelled
* ExecutionFailed
* ExecutionSucceeded
* ExecutionSuspensionRequested
* ExecutionSuspended
* ExecutionResumed
* ExecutionSuperseded
* ExecutionArchived

Event names MUST describe past facts. Events MUST NOT grant authorization, approval, cancellation, retry, or result-acceptance authority.

---

# 44. Event Envelope and Delivery

Every Execution Event MUST include Event ID, Event type and schema version, Execution ID and source version, Attempt ID where applicable, Task ID, Workflow ID, Workflow Step ID, Plan ID and version, occurred time, actor or component, correlation, causation, classification, and minimized payload.

Events MUST be immutable, secret-free, ordered by source Aggregate version where ordering is required, and delivered under at-least-once assumptions unless a stronger contract is separately defined. Consumers MUST deduplicate Event ID and validate schema, project, classification, and authority before issuing a command.

`ExecutionSucceeded` SHOULD identify accepted Attempt, capability, result and verification summaries, Artifact and external references, and completion time. `ExecutionStateBecameUnknown` SHOULD identify operation, uncertainty reason, evidence, observed time, and recommended recovery without credentials.

---

# 45. Persistence and Transaction Boundary

Persistence MUST preserve all Aggregate-owned data from Section 7, immutable Attempt and transition history, policy versions, timestamps, correlation, classification, and Event references.

One successful mutation transaction MUST normally include:

* Execution and applicable Attempt state
* Execution version increment
* transition, failure, result, timeout, or recovery record
* Domain Events
* required outbox records

Tool Invocation and Artifact state remain in their own ownership boundaries. External calls MUST NOT be assumed atomic with local persistence. A local commit followed by an external-call failure MUST be recoverable through durable intent and identity.

---

# 46. Outbox and Inbox

Every mutation producing an Integration Event MUST atomically persist authoritative state, source version, Domain Event, and outbox record. Publication failure MUST NOT roll back committed state. Outbox publication MUST be retryable and idempotent.

Subscribers to Tool, Workflow, approval, worker, and other Events MUST use a durable inbox or equivalent deduplication. Inbox handling MUST validate Event identity, schema, source, classification, project, correlation, and replay status. Duplicate delivery MUST not duplicate transitions, Attempt creation, retry scheduling, dispatch, evidence, or result acceptance.

Inbox acknowledgement and resulting local mutation SHOULD be atomic where required to prevent repeated business effects.

---

# 47. Workflow Boundary

Workflow owns Step readiness, authorization to request an Execution, Step-level retry and recovery coordination, and whether an accepted Execution result satisfies the Step. Execution owns Attempt lifecycle, concrete Tool association, timeout, cancellation, candidate and accepted Execution result, and external-state classification.

Execution MUST reference the Workflow and Step request identity and MUST NOT mutate Workflow state. Execution Events MAY cause the Workflow Application Service to issue separate Workflow commands. Execution success MUST NOT automatically complete a Workflow Step, Workflow, or Task.

Workflow-requested retry MUST create a new Attempt only through Execution commands and policy. Material capability or input change MUST return control to Workflow for replanning or replacement.

---

# 48. Tool Boundary

Tool Host owns Tool Registration, availability, health, capability resolution, Tool Invocation lifecycle, isolation, and normalized Tool result production. Execution records resolution and Invocation observations and consumes results.

Execution MUST communicate through the Tool Invocation Port, MUST NOT depend on Tool implementation or SDK types, and MUST NOT infer Tool state from process output alone. Tool failure MUST NOT mutate Execution directly. Tool result and Event observations require an authorized Execution command.

---

# 49. Artifact and Repository Boundaries

Artifact owns content identity, hash, location, media type, classification, integrity, and retention. Execution stores Artifact IDs and validation observations. Missing, corrupt, inaccessible, stale, or misclassified required Artifact MUST block result acceptance.

Repository and Git state are external state. A process exit code or local commit reference MUST NOT prove remote push or branch state. Verification MUST distinguish repository, branch, commit, tree, path, and remote identities and preserve evidence. Execution MUST use authorized Tool or verification Ports rather than direct Infrastructure access from Domain logic.

---

# 50. Security and Authorization

Execution operations MUST enforce authenticated identity where required, project and repository scope, capability permission, Tool and worker trust, path and network policy, approval, classification, least privilege, safe errors, and immutable security observations.

Authority MUST be re-evaluated immediately before protected dispatch and after material input, Plan, Tool, worker, branch, provider, trust, or policy change. Authorization denial MUST be explicit and MUST NOT be classified as transient Tool failure.

Protected branch writes, destructive actions, privileged process execution, external disclosure, remote worker invocation, high-risk retry, recovery, compensation, cancellation override, and acceptance override MUST receive the required authority and audit.

---

# 51. Classification, Privacy, and Secrets

Execution classification MUST propagate to prepared input, Attempt snapshots, dispatch requests, Events, read models, candidate and accepted results, evidence, Artifacts, external verification requests, audit, and logs. Derived data MUST remain at least as restrictive as material sources unless governed reclassification occurs.

Execution records SHOULD minimize source code, full command output, screenshots, prompts, personal data, and provider diagnostics. Large or sensitive content SHOULD use classified Artifact references.

Plaintext passwords, tokens, API keys, private keys, credentials, and secret environment values MUST NOT appear in Aggregate state, commands after boundary resolution, Events, read models, logs, evidence, or ordinary Artifacts. Execution MAY store scoped Secret References and purpose metadata. Adapters MAY resolve them only at runtime under authorization and MUST prevent persistence or telemetry leakage.

---

# 52. Human Authority

Human authority is final.

AI MAY recommend Tool selection, result interpretation, retry, recovery, verification, compensation, or failure classification. AI MUST NOT grant approval, broaden scope, lower classification, override cancellation, authorize protected dispatch, force Unknown to success or failure, waive mandatory evidence, or accept a Human-gated result.

Human overrides MUST still obey non-waivable security, integrity, classification, and ownership rules and MUST be audited.

---

# 53. Audit Contract

Audit is required for approval use, protected branch or destructive capability, external disclosure, secret-access authorization, privileged process execution, remote worker invocation, manual retry override, Unknown resolution, compensation, administrative cancellation, classification lowering, result-acceptance override, supersession with active effects, and governed deletion or restoration.

Audit MUST identify actor, action, target, purpose, authorization and approval, before and after state summaries, policy version, evidence, time, correlation, classification, and result. Audit is separate from logs and MUST be integrity-protected.

---

# 54. Observability and Metrics

Operations SHOULD record Execution, Attempt, Invocation, worker, command, dispatch, external operation, detailed state, expected and actual version, duration, result category, retry count, timeout, cancellation, correlation, causation, and classification-safe diagnostics.

Metrics MAY include created, started, succeeded, failed, cancelled, timed-out Attempt, retry, recovery, Unknown, late result, duplicate dispatch, version conflict, lease loss, worker loss, verification latency, and execution duration counts. Metrics and logs are non-authoritative and MUST avoid secrets and uncontrolled sensitive labels.

Observability failure MUST NOT change Domain outcome or justify success, failure, or retry.

---

# 55. Error Model

Baseline errors include:

* ExecutionNotFound
* ExecutionAlreadyExists
* ExecutionVersionConflict
* InvalidExecutionState
* InvalidExecutionTransition
* ExecutionWorkflowMismatch
* ExecutionStepMismatch
* ExecutionCapabilityMismatch
* ExecutionAlreadyTerminal
* ExecutionAttemptAlreadyActive
* ExecutionAttemptNotFound
* ExecutionAttemptNumberConflict
* ExecutionToolUnavailable
* ExecutionToolUnauthorized
* ExecutionWorkerUnavailable
* ExecutionApprovalRequired
* ExecutionCancellationInProgress
* ExecutionRetryNotAllowed
* ExecutionRetryLimitExceeded
* ExecutionRecoveryRequired
* ExecutionExternalStateUnknown
* ExecutionResultInvalid
* ExecutionResultStale
* ExecutionArtifactMissing
* ExecutionVerificationFailed
* ExecutionAcceptedResultConflict
* ExecutionIdempotencyConflict
* ExecutionLeaseConflict
* ExecutionAuthorizationDenied
* ExecutionClassificationViolation
* ExecutionPersistenceUnavailable
* ExecutionInternalFailure

Errors MUST have stable semantic code, category, safe message, retryability, target identity, expected and actual version where safe, correlation, classification, and protected detail reference. Infrastructure and provider exceptions MUST be normalized and MUST NOT leak credentials or unrestricted output.

---

# 56. Acceptance Criteria

The implementation MUST satisfy:

1. A valid Workflow request creates one `Created` Execution idempotently.
2. Preparation validates input, Artifact, authority, approval, capability, classification, timeout, and idempotency.
3. Only `Ready` creates a new Attempt.
4. Attempt IDs are stable and numbers are unique, monotonic, and never reused.
5. At most one active Attempt exists.
6. Dispatch has durable unique identity and duplicate dispatch does not duplicate business effect.
7. Tool and worker selection is compatible, authorized, trusted, and preserved.
8. Progress and heartbeat do not prove completion.
9. Candidate results are untrusted and immutable.
10. Required evidence and Artifacts are validated before acceptance.
11. Exactly one accepted result exists.
12. `Succeeded` is impossible without accepted result and confirmed required external state.
13. Attempt `AwaitingResult` exits only through evidence-supported outcomes in Section 14.1.
14. Timeout is recorded once and does not imply external failure.
15. Cancellation intent is durable and does not imply rollback.
16. Retry creates a new Attempt and preserves prior Attempt history.
17. Unknown non-idempotent state blocks blind retry.
18. Late and duplicate results are explicitly reconciled.
19. Recovery completion uses existing evidence-bearing commands; no implicit completion command exists.
20. Host restart and worker loss recover without assuming failure or redispatch safety.
21. Every successful mutation increments version and stale writes are rejected.
22. Lease loss prevents new owner actions by the stale coordinator without changing Domain outcome.
23. State, transition, Event, and outbox are atomic.
24. Inbox replay is idempotent.
25. Detailed `0330` states remain authoritative; coarse Architecture states are projections only.
26. Execution does not mutate Workflow, Tool Invocation, Approval, or Artifact state.
27. Classification is preserved and secrets are excluded.
28. Privileged actions and Unknown resolution are audited.
29. Human authority cannot be inferred or overridden.
30. Archival preserves complete required traceability.

---

# 57. Core Acceptance Scenarios

## 57.1 Successful Verified Result

Given an authorized `Ready` Execution with valid prepared input
When Attempt 1 is dispatched and returns a candidate result with required Artifacts
And verification confirms integrity and required external state
And `AcceptExecutionResult` is executed with the current version
Then Attempt 1 becomes `Succeeded`
And Execution becomes `Succeeded`
And the accepted result and outbox Events are persisted atomically.

## 57.2 Duplicate Dispatch After Lost Response

Given an Attempt whose dispatch intent is durable
And the dispatch response was lost
When recovery retries status lookup with the same dispatch identity
Then the existing Invocation is attached or uncertainty is recorded
And a second Invocation is not knowingly created.

## 57.3 Timeout of Non-Idempotent Work

Given a Running non-idempotent Attempt
When its deadline expires after request submission
Then the Attempt becomes `TimedOut`
And Execution becomes `Recovering` or `Unknown`
And retry remains blocked until authoritative external inspection proves safety.

## 57.4 Attempt AwaitingResult

Given an Attempt in `AwaitingResult`
When a normalized candidate result is observed
Then it becomes `AwaitingVerification` or `Succeeded` according to validation need
And absence of a result alone does not make it `Failed`.

## 57.5 Cancellation Race

Given a Running Execution
When cancellation and a candidate success arrive concurrently
Then optimistic concurrency accepts at most one current transition
And the losing observation is reloaded and reconciled
And external effects and late evidence remain visible.

## 57.6 Host Restart During Starting

Given durable Attempt and dispatch identity in `Starting`
When the Host restarts
Then recovery determines whether an Invocation exists before dispatching
And records its outcome through an existing command.

## 57.7 Worker Loss

Given a remote Running Attempt with an external operation ID
When the worker disconnects
Then disconnect is recorded as an observation
And authoritative status inspection occurs where possible
And disappearance alone does not produce success, failure, or retry.

## 57.8 Late Result After Retry

Given Attempt 1 timed out and Attempt 2 is active
When a late success for Attempt 1 arrives
Then it is reconciled as evidence, stale, conflict, Human review, or compensation input
And it does not silently replace current state or accepted result.

## 57.9 Recovery Completion

Given an open recovery record
When authoritative external evidence confirms the expected result
Then `RecordExternalState` or `RecordVerificationResult` records that evidence
And an allowed outcome command transitions the Execution
And `ExecutionRecoveryCompleted` identifies the producer command
And no undocumented `CompleteExecutionRecovery` authority is used.

## 57.10 Architecture Projection

Given a detailed `AwaitingVerification` Execution
When a legacy coarse read projection is requested
Then it may report coarse `Running`
And authoritative state remains `AwaitingVerification`
And the projection grants no `Running` transition not allowed by Section 11.

---

# 58. Domain Test Requirements

Domain tests MUST cover Aggregate creation, identities, version increment, all Execution states, every allowed and invalid Execution transition, all Attempt states, every allowed and invalid Attempt transition, one-active-Attempt, monotonic numbering, immutable terminal Attempts, prepared input, Tool resolution, Invocation attachment, progress, AwaitingResult outcomes, candidate result, validation, acceptance, failure classification, timeout, cancellation, retry, suspension, resume, recovery, Unknown resolution, supersession, archival, late result, duplicate result, and conflicting acceptance.

Transition matrix tests MUST be generated or maintained so every source-target pair is positively or negatively asserted.

---

# 59. Application Service and Port Test Requirements

Application Service tests MUST cover authorization before mutation, policy evaluation, Aggregate load and save, expected version, outbox atomicity, external call after durable intent, dispatch reconciliation, cancellation propagation, audit, error normalization, and correlation.

Port contract tests MUST cover capability resolution, dispatch idempotency, lost response, status lookup, cancellation levels, worker authentication, normalized failure, Unknown response, Artifact validation, external-state evidence, timeout, cancellation token propagation, and provider-type isolation.

---

# 60. Persistence and Event Test Requirements

Persistence tests MUST cover complete round trip, all detailed states, Attempt history and numbering, Tool and Invocation observations, candidate and accepted result, Artifact references, external state, verification, timeout, retry, cancellation, recovery, classification, transition history, archival, corrupted and unsupported versions, transaction rollback, and version conflict.

Event tests MUST cover envelope fields, source-version order, payload minimization, secret exclusion, state-and-outbox atomicity, publication retry, inbox deduplication, duplicate delivery, replay, stale Event, classification denial, and `ExecutionRecoveryCompleted` producer traceability.

---

# 61. Concurrency, Idempotency, and Lease Test Requirements

Tests MUST cover concurrent Attempt creation, duplicate creation command, duplicate dispatch, conflicting dispatch payload, duplicate Invocation attachment, timeout versus result, cancellation versus success, retry versus late result, recovery versus completion, two acceptors, stale expected version, lease acquisition and renewal conflicts, lease expiration, fenced stale owner, lease loss during dispatch, and new-owner recovery.

Tests MUST prove exactly one business effect where required without claiming exactly-once transport delivery.

---

# 62. Recovery and Resilience Test Requirements

Recovery tests MUST cover restart in every nonterminal detailed state, graceful and ungraceful Host shutdown, commit before Event publication, dispatch before response persistence, missing Invocation reference, orphan invocation, worker disconnect, stale heartbeat, process crash, duplicate dispatch, result transport loss, missing or corrupt Artifact, repository conflict, Git push uncertainty, file-save uncertainty, external verifier unavailable, cancellation during restart, retry due during outage, Unknown persisting, Human review, and recovery result validation.

Fault-injection tests SHOULD exercise failure before and after each local persistence and external Port boundary.

---

# 63. Security and Architecture Test Requirements

Security tests MUST cover unauthorized creation and Attempt start, invalid or expired approval, untrusted Tool and worker, cross-project and repository access, path traversal, network denial, protected branch approval, destructive capability, classification mismatch and lowering, secret-bearing input and result, restricted query, privileged retry and cancellation override audit, forged evidence, malicious Artifact, Unknown forced-success denial, and acceptance override.

Architecture tests MUST verify Execution Domain has no Tool, process, network, storage, Event Bus, UI, scheduler, or provider SDK dependency; Execution does not mutate Workflow, Tool Invocation, Approval, or Artifact; Ports are provider-neutral; Events grant no authority; detailed lifecycle is retained; and coarse projections cannot drive transitions.

---

# 64. Query, Read Model, and Performance Test Requirements

Query tests MUST cover authorization filtering, classification filtering, not found, archived access, stable ordering, pagination, freshness, stale projection labels, authoritative state selection, candidate-versus-accepted distinction, and coarse compatibility projection.

Performance and load tests SHOULD cover bounded progress volume, large Attempt history pagination, recovery scan, retry-due discovery, lease contention, outbox backlog, inbox replay, read-model lag, dispatch backpressure, and Artifact-reference behavior. Exact objectives belong to Configuration or measured baselines. Unbounded queues, result payloads, progress history, and recovery scans MUST be prohibited unless explicitly justified.

---

# 65. Compatibility Requirements

Compatibility applies to Execution and Attempt state meaning, transition authority, commands, policies, query semantics, Event schemas, failure and external-state categories, retry and recovery decisions, idempotency classification, evidence meaning, error codes, and read-model fields.

Changed semantic meaning is breaking. Additive fields MUST be ignorable where designated. Consumers MUST tolerate duplicate Events and compatible newer schema versions according to Event policy. Historical state and evidence MUST NOT be reinterpreted silently.

The Architecture compatibility mapping in Section 15 is mandatory transitional behavior. Its removal is a breaking change and requires an upstream correction or ADR, migration plan, consumer inventory, and compatibility tests.

---

# 66. Migration Requirements

Migration MUST preserve:

* Execution, Task, Workflow, Step, Plan, Attempt, Invocation, and external-operation identities
* detailed Execution and Attempt states and original semantic meaning
* Execution version and Attempt numbers
* prepared input and policy snapshots
* Tool and worker observations
* dispatch and command idempotency records needed for safe retention
* timeout, retry, cancellation, recovery, and supersession history
* candidate and accepted results, failures, verification, evidence, and Artifacts
* external-state and Unknown history
* transitions, Events, correlation, classification, and audit references

Migration MUST detect invalid state pairs, duplicate active Attempts, reused Attempt numbers, conflicting accepted results, missing required references, unsupported versions, and coarse-only ambiguous records. Ambiguous coarse historical state MUST be migrated to an explicit detailed state only with documented evidence or retained as an explicit compatibility/Unknown condition; it MUST NOT be guessed.

Migration MUST preserve outbox and inbox deduplication safety across upgrade and rollback. A state-model migration requires restart and recovery tests for in-flight Executions.

---

# 67. Initial Implementation Baseline

The initial implementation SHOULD provide the Execution Aggregate, Attempt Entity, detailed lifecycle, Application Service, Repository and Integration Ports, all commands in Sections 18-24, policies, prepared input, dispatch identity, progress, result and Artifact validation, timeout, cancellation, retry, recovery, Unknown, optimistic concurrency, ownership and dispatch leases where distributed coordination exists, queries, read models, Events, outbox, inbox, authorization, classification, audit, restart recovery, worker-loss recovery, and required tests.

---

# 68. Future Evolution

Future capabilities MAY include checkpointed Attempts, resumable streaming, distributed Attempt migration, resource and cost budgets, deterministic replay, speculative Attempts, redundant verification, quorum acceptance, advanced compensation, and remote attestation.

Future additions MUST preserve identity, one-active-Attempt semantics unless the Domain explicitly changes, immutable history, evidence-based acceptance, explicit Unknown, Human authority, provider neutrality, and safe migration. `CompleteExecutionRecovery` is not future-compatible merely by implementation convention; it requires the Domain change described in Section 23.4.

---

# 69. Downstream Traceability

This document will be referenced by:

* Execution API Specification
* Execution Aggregate and Application Service implementation
* Execution Repository and read-model implementations
* scheduler, dispatcher, lease, retry, timeout, and recovery coordinators
* Tool Host and remote worker adapters
* Artifact and external-state verification adapters
* Execution Event contracts and subscribers
* authorization, security, persistence, migration, and acceptance tests
* operations monitoring and recovery procedures
* state-model correction and distributed-coordination ADRs

---

# 70. References

* `AGENTS.md`
* `Agent09_Custom_GPT_Handoff.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/04-Specification/0420-WorkflowSpecification.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`

---

# 71. Final Principle

An Execution is the authoritative, durable record of one governed effort to satisfy one Workflow Step across concrete Attempts.

Its Specification must ensure that execution is:

* identity-stable
* versioned and concurrency-safe
* capability-driven and provider-neutral
* idempotently dispatched
* timeout- and cancellation-aware
* retry-safe and recoverable
* explicit about external uncertainty
* evidence- and integrity-driven
* classification-safe and secret-free
* auditable and observable
* bounded by Workflow, Tool, Artifact, and Human authority
* never silently duplicated
* never blindly retried in Unknown external state
* never declared successful without a validated accepted result
* never allowed to trade recoverability for invented certainty
