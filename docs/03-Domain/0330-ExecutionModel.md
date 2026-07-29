# 0330-ExecutionModel.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Execution Model                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| Document ID  | DOM-0330                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| Version      | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| Owner        | Agent09 Domain Team                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md`, `docs/02-architecture/0270-DeploymentArchitecture.md`, `docs/02-architecture/0280-ExtensionArchitecture.md`, `docs/02-architecture/0290-SecurityArchitecture.md`, `docs/03-Domain/0300-DomainOverview.md`, `docs/03-Domain/0310-TaskModel.md`, `docs/03-Domain/0320-WorkflowModel.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |

---

# 1. Purpose

This document defines the Agent09 Execution Domain model.

It establishes:

* The Execution Aggregate
* Execution identity
* Execution states
* Execution Attempt states
* Workflow Step association
* capability requirements
* Tool resolution observations
* Tool Invocation association
* input preparation
* dispatch
* progress
* timeout
* cancellation
* result collection
* result validation
* result acceptance
* failure classification
* retry eligibility
* idempotency
* external-state uncertainty
* recovery
* verification
* concurrency
* leases
* Domain Events
* commands
* queries
* security
* audit
* persistence
* invariants

The Execution Model is the authoritative Domain definition of a managed attempt to perform one Workflow Step.

---

# 2. Scope

This document covers:

* Execution creation
* Execution activation
* Execution Attempts
* Attempt sequencing
* capability binding
* execution input
* Tool selection observation
* Tool Invocation references
* attempt progress
* attempt timeout
* cancellation
* attempt completion
* execution result
* result verification
* failure classification
* retry decision inputs
* retry limits
* backoff metadata
* external side-effect uncertainty
* execution suspension
* execution recovery
* execution completion
* execution failure
* execution archival
* execution transition history
* execution concurrency
* restart recovery
* worker loss
* duplicate results
* late results

This document does not define:

* Tool implementation internals
* Tool registration internals
* exact process execution protocol
* exact remote worker protocol
* exact scheduler technology
* exact persistence schema
* exact Event Bus
* exact timeout timer implementation
* exact retry library
* exact API payloads
* exact result serializer
* exact artifact-store implementation

Those details belong to `0340-ToolModel.md`, Specification, API, Development, Deployment, and ADR documents.

---

# 3. Execution Domain Intent

An Execution represents the managed performance of one Workflow Step.

An Execution is not:

* a Task
* a Workflow
* a Workflow Step
* a Tool
* a Tool process
* a Tool Invocation
* a model response
* a retry counter
* an operating-system process
* a queue message
* an external provider request

The Execution exists to coordinate the controlled boundary between:

* Workflow intent
* capability requirement
* Tool invocation
* external side effect
* validation
* accepted result

---

# 4. Execution Definition

An Execution is a durable Aggregate representing one managed effort to satisfy one Workflow Step.

```text id="exe001"
Workflow Step
    |
    v
Execution
    |
    +--> Execution Attempt 1
    |         |
    |         v
    |    Tool Invocation
    |
    +--> Execution Attempt 2
              |
              v
         Tool Invocation
```

An Execution may contain multiple Attempts.

Each Attempt represents one concrete effort.

---

# 5. Execution Aggregate

## 5.1 Aggregate Root

`Execution`

## 5.2 Aggregate Members

The Execution Aggregate may contain:

* Execution Attempt
* Execution Input Reference
* Tool Selection Observation
* Tool Invocation Reference
* Attempt Progress Record
* Attempt Failure
* Attempt Result
* Result Validation Record
* External-State Verification
* Retry Decision
* Cancellation Record
* Execution Result
* Execution Transition

## 5.3 Aggregate Boundary

The Execution Aggregate owns:

* Execution identity
* Workflow and Step references
* capability requirement
* current Execution state
* Attempt identities
* Attempt sequence
* Attempt states
* current active Attempt
* timeout policy
* cancellation intent
* retry observations
* accepted result
* failure outcome
* external-state classification
* transition history
* Execution version

The Execution Aggregate does not own:

* Workflow state
* Workflow Step state
* Tool registration state
* Tool health
* Tool Invocation internal state
* Artifact content
* external-system state
* scheduler queues
* worker lifecycle
* repository state

It stores references and observations.

---

# 6. Execution Aggregate Responsibilities

The Execution Aggregate is responsible for:

1. Binding one Execution to one Workflow Step.
2. Preserving the required capability.
3. Creating monotonic Execution Attempts.
4. Enforcing one active Attempt at a time.
5. Preserving Attempt history.
6. Recording Tool selection observations.
7. Recording Tool Invocation references.
8. Recording progress observations.
9. Tracking cancellation intent.
10. Tracking timeout observations.
11. Classifying Attempt outcomes.
12. Preserving unknown external state.
13. Evaluating retry eligibility inputs.
14. Recording verification results.
15. Accepting a valid final result.
16. Recording terminal failure.
17. Enforcing optimistic concurrency.
18. Producing Execution Domain Events.
19. Preserving correlation and causation.
20. Rejecting stale or conflicting results.

---

# 7. Execution Identity

## 7.1 Execution ID

Every Execution has one stable Execution ID.

The Execution ID:

* is assigned once
* is unique
* is opaque
* remains stable across Attempts
* remains stable across timeout
* remains stable across suspension
* remains stable across recovery
* does not change when Tool implementation changes
* does not change when worker changes

## 7.2 Workflow Association

Every Execution references:

* one Task ID
* one Workflow ID
* one Workflow Step ID
* one Plan ID
* one Plan version
* one capability requirement

## 7.3 Execution Replacement

A replacement Execution receives a new Execution ID only when the Workflow decides that a new Execution rather than a new Attempt is required.

---

# 8. Execution State

The baseline Execution states are:

| State                  | Meaning                                                    |
| ---------------------- | ---------------------------------------------------------- |
| `Created`              | Execution exists but has not begun                         |
| `Preparing`            | Inputs and execution prerequisites are being prepared      |
| `Ready`                | Execution may start an Attempt                             |
| `Starting`             | A new Attempt is being created or dispatched               |
| `Running`              | An Attempt is active                                       |
| `AwaitingResult`       | Tool work may be complete but result collection is pending |
| `AwaitingVerification` | Result requires validation or external-state verification  |
| `RetryPending`         | Another Attempt is permitted but not yet started           |
| `Recovering`           | Recovery or state inspection is active                     |
| `Suspending`           | Suspension is being coordinated                            |
| `Suspended`            | Execution is durably paused                                |
| `Cancelling`           | Cancellation is propagating                                |
| `Cancelled`            | Execution ended by cancellation                            |
| `Failed`               | Execution ended without an accepted result                 |
| `Succeeded`            | Execution produced an accepted result                      |
| `Unknown`              | Required external outcome cannot currently be determined   |
| `Superseded`           | Another Execution or Workflow replaced this Execution      |
| `Archived`             | Terminal Execution was removed from active views           |

---

# 9. Execution State Categories

## 9.1 Pre-Run States

* `Created`
* `Preparing`
* `Ready`
* `Starting`

## 9.2 Active States

* `Running`
* `AwaitingResult`
* `AwaitingVerification`
* `RetryPending`
* `Recovering`
* `Suspending`
* `Suspended`
* `Cancelling`
* `Unknown`

## 9.3 Terminal States

* `Cancelled`
* `Failed`
* `Succeeded`
* `Superseded`

## 9.4 Retention State

* `Archived`

---

# 10. Execution Lifecycle

```text id="exe002"
Created
   |
   v
Preparing
   |
   +--> Failed
   +--> Suspended
   |
   v
Ready
   |
   v
Starting
   |
   +--> RetryPending
   +--> Failed
   +--> Cancelling
   |
   v
Running
   |
   +--> AwaitingResult
   +--> AwaitingVerification
   +--> RetryPending
   +--> Recovering
   +--> Unknown
   +--> Cancelling
   +--> Failed
   +--> Succeeded
   |
   v
AwaitingVerification
   |
   +--> Succeeded
   +--> RetryPending
   +--> Recovering
   +--> Unknown
   +--> Failed
   +--> Cancelling

RetryPending
   |
   +--> Ready
   +--> Suspended
   +--> Failed
   +--> Cancelling

Recovering
   |
   +--> Ready
   +--> AwaitingVerification
   +--> Succeeded
   +--> Unknown
   +--> Suspended
   +--> Failed
   +--> Cancelling

Unknown
   |
   +--> AwaitingVerification
   +--> Succeeded
   +--> RetryPending
   +--> Recovering
   +--> Suspended
   +--> Failed
   +--> Cancelling

Cancelling
   |
   +--> Cancelled
   +--> Unknown
   +--> Failed
```

---

# 11. Created State

An Execution in `Created`:

* has identity
* references one Workflow Step
* preserves the capability requirement
* has no Attempt
* has no Tool Invocation
* cannot be reported as running
* cannot have a result

## 11.1 Created Invariants

* Workflow Step reference exists.
* capability exists.
* Task and Workflow correlation exists.
* no active Attempt exists.
* no terminal result exists.

---

# 12. Preparing State

An Execution in `Preparing` is assembling prerequisites.

Preparation may include:

* resolving input references
* validating required artifacts
* validating repository scope
* validating authorization
* validating approval
* determining idempotency
* determining timeout
* evaluating worker requirements
* checking capability availability

## 12.1 Preparation Outcomes

* Ready
* Blocked through Workflow coordination
* ApprovalRequired through Workflow coordination
* InvalidInput
* AuthorizationDenied
* Failed
* Suspended

## 12.2 Preparing Invariants

* no Tool Invocation has started.
* prepared input is immutable once an Attempt starts.
* secret values are not persisted.
* preparation failure does not create a false Attempt.

---

# 13. Ready State

An Execution in `Ready`:

* has valid prepared inputs
* has valid capability requirement
* has valid policy observations
* is eligible to create a new Attempt
* has no active Attempt

## 13.1 Ready Invariants

* no active Attempt exists.
* cancellation is not pending.
* retry delay has elapsed where applicable.
* approval is valid where required.
* external state does not prohibit a new Attempt.

---

# 14. Starting State

An Execution enters `Starting` while:

* creating a new Attempt
* resolving Tool implementation
* reserving a worker
* creating a Tool Invocation
* dispatching the invocation

## 14.1 Starting Risks

* duplicate dispatch
* worker reservation loss
* Tool unavailable
* Host crash
* partial invocation creation
* cancellation during dispatch

## 14.2 Starting Invariants

* new Attempt ID is unique.
* Attempt number is monotonic.
* dispatch idempotency key exists.
* at most one Attempt may become active.
* partial startup is recoverable.

---

# 15. Running State

An Execution in `Running` has one active Attempt.

The Attempt may be:

* invoking a local Tool
* invoking a remote Tool
* waiting for process completion
* receiving progress
* producing artifacts
* performing an external side effect

## 15.1 Running Invariants

* active Attempt exists.
* active Attempt belongs to the Execution.
* at most one active Attempt exists.
* Tool Invocation reference exists or startup recovery is explicit.
* cancellation remains observable.
* timeout policy remains active.

---

# 16. AwaitingResult State

An Execution may enter `AwaitingResult` when:

* remote work reports completion but normalized result is not stored
* process ended but output parsing is pending
* Tool Invocation completed but artifacts are still being registered
* worker response is delayed
* result transport is incomplete

## 16.1 AwaitingResult Invariants

* active Attempt remains identifiable.
* external operation reference is preserved.
* timeout or recovery policy remains active.
* success is not assumed.

---

# 17. AwaitingVerification State

An Execution enters `AwaitingVerification` when a candidate result exists but requires additional validation.

Examples:

* Git commit hash must be verified
* remote branch must contain expected commit
* file hash must match expected content
* build artifact must exist
* screenshot must be readable
* image comparison must pass threshold
* generated document must pass syntax check
* provider response must satisfy schema

## 17.1 Verification Invariants

* candidate result is preserved.
* verification method is explicit.
* required evidence is referenced.
* unknown verification does not become success.
* verification failure may allow retry or recovery.
* verification history is immutable.

---

# 18. RetryPending State

An Execution enters `RetryPending` when:

* another Attempt is permitted
* retry delay may be required
* prior Attempt is terminal
* external state is safe enough for retry

## 18.1 RetryPending Invariants

* no active Attempt exists.
* previous Attempt remains immutable.
* retry reason exists.
* next Attempt number is known.
* earliest retry time is recorded where applicable.
* cancellation prevents retry.
* unknown non-idempotent state prevents blind retry.

---

# 19. Recovering State

An Execution enters `Recovering` when normal retry is insufficient.

Recovery may include:

* inspect external state
* attach an existing Tool Invocation
* query remote Worker
* inspect process
* verify repository state
* repair workspace
* restore temporary files
* choose an alternative Tool
* choose an alternative worker
* request Human review
* prepare compensation

## 19.1 Recovering Invariants

* recovery trigger is recorded.
* selected recovery action is recorded.
* recovery does not erase Attempt history.
* non-idempotent side effects are inspected.
* material capability change may require Workflow replanning.
* recovery result is explicit.

---

# 20. Suspending State

An Execution enters `Suspending` while active work is being paused or safely classified.

Actions may include:

* request Tool pause where supported
* request cancellation at safe boundary
* stop progress streaming
* preserve external operation ID
* release nonessential resources
* persist current state

## 20.1 Suspending Invariants

* no new Attempt starts.
* active Tool operation remains visible.
* suspension is not declared complete until state is safe or explicit.
* unknown state remains possible.

---

# 21. Suspended State

An Execution in `Suspended` is durably paused.

It may have:

* no active Attempt
* paused external operation
* uncertain external operation requiring future inspection
* retry schedule on hold

## 21.1 Suspended Invariants

* no new Attempt starts.
* resumption requires reevaluation.
* approval may expire during suspension.
* Tool health may change.
* input and artifact validity may require revalidation.

---

# 22. Cancelling State

An Execution enters `Cancelling` when cancellation is requested.

The Execution Engine may:

* request Tool Invocation cancellation
* stop result acceptance for obsolete work
* wait for process termination
* inspect external side effects
* preserve partial artifacts
* determine whether the operation is cancellable

## 22.1 Cancelling Invariants

* cancellation actor or cause is recorded.
* cancellation time is recorded.
* no new Attempt starts.
* non-cancellable operation remains visible.
* cancellation does not imply external rollback.
* late result is reconciled.

---

# 23. Cancelled State

An Execution enters `Cancelled` when cancellation has completed according to policy.

## 23.1 Cancelled Invariants

* no active Attempt remains unless explicitly detached and classified.
* accepted success result does not exist.
* cancellation outcome exists.
* partial artifacts remain referenced where policy requires.
* cancellation is terminal.
* cancellation is distinct from failure.

---

# 24. Failed State

An Execution enters `Failed` when no accepted result can be produced under the allowed Attempt and recovery policy.

Causes may include:

* permanent input failure
* authorization denial
* retry exhaustion
* unrecoverable Tool failure
* invalid output
* required artifact missing
* external state confirmed failed
* recovery failure
* policy rejection

## 24.1 Failed Invariants

* failure outcome exists.
* failure category exists.
* Attempt history exists where Attempts occurred.
* retry eligibility was evaluated.
* unknown external state is not silently converted to failure.
* failure is terminal.

---

# 25. Succeeded State

An Execution enters `Succeeded` when an accepted result satisfies the Execution requirement.

## 25.1 Success Invariants

* accepted result exists.
* result validation passed.
* required artifacts exist.
* required external state is confirmed.
* accepted result belongs to the current Execution.
* no unresolved required uncertainty remains.
* success is terminal.

---

# 26. Unknown State

An Execution enters `Unknown` when Agent09 cannot determine whether a required external side effect completed.

Examples:

* Git push connection lost
* remote Worker disconnected during save
* PowerPoint process crashed during save
* external API timed out after request submission
* process exit was lost
* Host crashed after dispatch but before result persistence

## 26.1 Unknown Invariants

* success is not reported.
* failure is not assumed.
* external operation reference is preserved.
* idempotency classification is preserved.
* retry is blocked until safe evaluation.
* recovery or Human review is required.
* unknown reason and evidence are recorded.

---

# 27. Superseded State

An Execution enters `Superseded` when:

* replacement Execution is created
* replacement Workflow takes ownership
* capability requirement materially changes
* prior Execution result is no longer applicable

## 27.1 Superseded Invariants

* replacement reference exists where applicable.
* prior history remains readable.
* active work is stopped or classified.
* accepted evidence may be reused only through explicit validation.
* supersession is terminal.

---

# 28. Archived State

A terminal Execution may enter `Archived`.

Archival preserves:

* outcome
* Attempt history
* Tool Invocation references
* artifacts
* verification
* audit
* transition history

Archival is not deletion.

---

# 29. Execution Transition Matrix

| From                 | To                   | Allowed           |
| -------------------- | -------------------- | ----------------- |
| Created              | Preparing            | Yes               |
| Created              | Cancelled            | Yes               |
| Preparing            | Ready                | Yes               |
| Preparing            | Suspended            | Yes               |
| Preparing            | Failed               | Yes               |
| Preparing            | Cancelling           | Yes               |
| Ready                | Starting             | Yes               |
| Ready                | Suspended            | Yes               |
| Ready                | Cancelling           | Yes               |
| Ready                | Failed               | Yes               |
| Starting             | Running              | Yes               |
| Starting             | RetryPending         | Yes               |
| Starting             | Recovering           | Yes               |
| Starting             | Unknown              | Yes               |
| Starting             | Cancelling           | Yes               |
| Starting             | Failed               | Yes               |
| Running              | AwaitingResult       | Yes               |
| Running              | AwaitingVerification | Yes               |
| Running              | RetryPending         | Yes               |
| Running              | Recovering           | Yes               |
| Running              | Unknown              | Yes               |
| Running              | Cancelling           | Yes               |
| Running              | Failed               | Yes               |
| Running              | Succeeded            | Yes               |
| AwaitingResult       | AwaitingVerification | Yes               |
| AwaitingResult       | RetryPending         | Yes               |
| AwaitingResult       | Recovering           | Yes               |
| AwaitingResult       | Unknown              | Yes               |
| AwaitingResult       | Cancelling           | Yes               |
| AwaitingResult       | Failed               | Yes               |
| AwaitingVerification | Succeeded            | Yes               |
| AwaitingVerification | RetryPending         | Yes               |
| AwaitingVerification | Recovering           | Yes               |
| AwaitingVerification | Unknown              | Yes               |
| AwaitingVerification | Cancelling           | Yes               |
| AwaitingVerification | Failed               | Yes               |
| RetryPending         | Ready                | Yes               |
| RetryPending         | Suspended            | Yes               |
| RetryPending         | Cancelling           | Yes               |
| RetryPending         | Failed               | Yes               |
| Recovering           | Ready                | Yes               |
| Recovering           | AwaitingVerification | Yes               |
| Recovering           | Succeeded            | Yes               |
| Recovering           | Unknown              | Yes               |
| Recovering           | Suspended            | Yes               |
| Recovering           | Cancelling           | Yes               |
| Recovering           | Failed               | Yes               |
| Suspending           | Suspended            | Yes               |
| Suspending           | Unknown              | Yes               |
| Suspending           | Failed               | Policy-controlled |
| Suspended            | Preparing            | Policy-controlled |
| Suspended            | Ready                | Yes               |
| Suspended            | Recovering           | Yes               |
| Suspended            | Cancelling           | Yes               |
| Unknown              | AwaitingVerification | Yes               |
| Unknown              | Succeeded            | Yes               |
| Unknown              | RetryPending         | Yes               |
| Unknown              | Recovering           | Yes               |
| Unknown              | Suspended            | Yes               |
| Unknown              | Cancelling           | Yes               |
| Unknown              | Failed               | Yes               |
| Cancelling           | Cancelled            | Yes               |
| Cancelling           | Unknown              | Yes               |
| Cancelling           | Failed               | Policy-controlled |
| Cancelled            | Archived             | Yes               |
| Failed               | Archived             | Yes               |
| Succeeded            | Archived             | Yes               |
| Superseded           | Archived             | Yes               |

All unspecified transitions are invalid.

---

# 30. Execution Attempt

An Execution Attempt is an Entity within the Execution Aggregate.

It represents one concrete effort to satisfy the Execution.

## 30.1 Attempt Identity

Each Attempt has:

* Attempt ID
* Execution ID
* Attempt number
* created timestamp
* started timestamp
* ended timestamp
* Tool selection observation
* Tool Invocation reference
* state
* failure
* candidate result
* external operation reference

## 30.2 Attempt Rules

* Attempt ID is stable.
* Attempt number starts at one.
* Attempt numbers are strictly monotonic.
* Attempt numbers are not reused.
* terminal Attempt is immutable.
* retry creates a new Attempt.
* one Execution has at most one active Attempt.
* an Attempt belongs to one Execution.

---

# 31. Execution Attempt States

The baseline Attempt states are:

| State                  | Meaning                                               |
| ---------------------- | ----------------------------------------------------- |
| `Created`              | Attempt identity exists                               |
| `ResolvingTool`        | Tool implementation is being selected                 |
| `Dispatching`          | Tool Invocation is being created or sent              |
| `Running`              | Tool Invocation is active                             |
| `AwaitingResult`       | Tool result is pending                                |
| `AwaitingVerification` | Candidate result requires verification                |
| `Cancelling`           | Attempt cancellation is in progress                   |
| `Cancelled`            | Attempt ended by cancellation                         |
| `TimedOut`             | Attempt exceeded its allowed duration                 |
| `Failed`               | Attempt ended unsuccessfully                          |
| `Succeeded`            | Attempt produced a valid candidate or accepted result |
| `Unknown`              | External outcome cannot be determined                 |
| `Superseded`           | Another Attempt replaced this Attempt                 |

---

# 32. Attempt Lifecycle

```text id="exe003"
Created
   |
   v
ResolvingTool
   |
   +--> Failed
   |
   v
Dispatching
   |
   +--> Running
   +--> Unknown
   +--> Failed
   +--> Cancelling
   |
   v
Running
   |
   +--> AwaitingResult
   +--> AwaitingVerification
   +--> Succeeded
   +--> TimedOut
   +--> Unknown
   +--> Cancelling
   +--> Failed

AwaitingVerification
   |
   +--> Succeeded
   +--> Failed
   +--> Unknown
   +--> Cancelling

Cancelling
   |
   +--> Cancelled
   +--> Unknown
   +--> Failed
```

---

# 33. Attempt Creation

An Attempt is created only when:

* Execution is `Ready`
* no active Attempt exists
* cancellation is not pending
* retry timing allows
* retry limit allows
* approval remains valid
* external state is safe
* expected Execution version matches

Attempt creation records the policy snapshot used.

---

# 34. Attempt Number

Attempt number is a monotonic integer within one Execution.

Examples:

* Attempt 1
* Attempt 2
* Attempt 3

Attempt number is not:

* Tool retry count internal to a provider
* network retry count
* process restart count
* Workflow retry count
* global sequence number

Internal provider retries should be exposed when relevant but do not replace Attempt identity.

---

# 35. Prepared Execution Input

Prepared input is an immutable description of what the Attempt may use.

It may include references to:

* repository
* branch
* working directory
* source artifacts
* Context Package
* command arguments
* Tool-specific normalized request
* acceptance criteria
* timeout
* classification
* authorization scope
* approval reference

## 35.1 Input Rules

* input is validated before dispatch.
* secret values are referenced, not persisted.
* provider-specific SDK types are excluded.
* paths are canonicalized.
* classification is preserved.
* material input change requires a new Attempt or new Execution.
* Attempt input snapshot is immutable.

---

# 36. Capability Requirement

An Execution requires one capability or an explicitly defined capability composition.

The capability requirement may include:

* Capability ID
* capability version
* required platform
* required side-effect class
* required artifact outputs
* timeout support
* cancellation support
* idempotency requirement
* trust requirement
* permission scope

## 36.1 Capability Rules

* capability is provider-neutral.
* Tool identity is not embedded in the Workflow Plan.
* selected Tool must satisfy the capability.
* Tool substitution must preserve required semantics.
* materially different capability requires replanning.

---

# 37. Tool Resolution Observation

The Tool Host owns Tool registration and resolution.

The Execution records an observation containing:

* selected Tool ID
* Tool version
* capability version
* extension identity
* worker identity
* trust level
* resolution timestamp
* policy rationale
* health observation

## 37.1 Resolution Rules

* Tool selection does not change capability requirement.
* unavailable Tool may trigger alternative resolution.
* Tool resolution is reevaluated for each Attempt where policy allows.
* selected Tool must be authorized.
* resolution history is preserved.

---

# 38. Tool Invocation Association

Each Attempt may reference one primary Tool Invocation.

An Attempt may reference additional verification or cleanup invocations only when explicitly modeled.

## 38.1 Tool Invocation Reference

* Tool Invocation ID
* Tool ID
* capability
* worker
* external operation ID
* dispatch timestamp
* observed state
* result reference

## 38.2 Ownership Rule

The Tool Invocation Aggregate owns Tool operation state.

The Execution observes and consumes the result.

---

# 39. Dispatch Idempotency

Every dispatch should use an idempotency key where supported.

The key may be derived from:

* Execution ID
* Attempt ID
* Tool Invocation ID
* capability
* target scope

## 39.1 Dispatch Rules

* duplicate dispatch with same key should return the existing invocation.
* conflicting duplicate is rejected.
* idempotency key is not reused for another Attempt.
* remote workers preserve dispatch identity.
* Host restart recovery uses the key to locate prior dispatch.

---

# 40. Attempt Progress

Progress may include:

* percentage
* phase
* message
* current artifact
* processed item count
* estimated completion
* heartbeat

## 40.1 Progress Rules

* progress is observational.
* progress does not change terminal outcome.
* progress may be stale.
* progress content is bounded.
* secret values are prohibited.
* progress is correlated to Attempt and Tool Invocation.
* duplicate progress is tolerated.
* decreasing percentage may be allowed only when semantics are explicit.

---

# 41. Heartbeat

A long-running Tool Invocation may emit a heartbeat.

Heartbeat includes:

* Attempt ID
* Tool Invocation ID
* observed timestamp
* worker identity
* optional phase
* optional resource status

Heartbeat absence may trigger health inspection but does not alone prove failure.

---

# 42. Timeout Model

Timeout limits the duration of:

* preparation
* Tool resolution
* dispatch
* Tool Invocation
* result collection
* verification
* cancellation
* recovery

## 42.1 Timeout Fields

* timeout type
* duration
* start time
* deadline
* policy version
* grace period
* action on expiry

## 42.2 Timeout Rules

* timeout is explicit.
* timeout uses an abstract clock.
* timeout does not imply external side effect failed.
* timeout may create `TimedOut`, `Unknown`, `RetryPending`, or `Recovering`.
* non-idempotent timeout requires external-state evaluation.
* timeout history is preserved.

---

# 43. Attempt Timeout

When an Attempt deadline expires:

1. timeout is recorded.
2. Tool cancellation may be requested.
3. external operation state is evaluated.
4. Attempt outcome is classified.
5. retry eligibility is evaluated.
6. Execution state is updated.

A timed-out Attempt may still produce a late result.

---

# 44. Cancellation Model

Cancellation may originate from:

* Task
* Workflow
* Human
* security policy
* administrative action
* Host shutdown
* supersession

## 44.1 Cancellation Request

A cancellation request includes:

* actor or cause
* reason
* timestamp
* scope
* force policy
* correlation

## 44.2 Cancellation Support Levels

* Immediate
* Cooperative
* BestEffort
* Unsupported

## 44.3 Cancellation Rules

* cancellation intent is durable.
* no new Attempt starts.
* Tool cancellation support is observed.
* non-cancellable external side effects remain visible.
* cancellation does not imply rollback.
* late completion is reconciled.
* cancellation is distinct from timeout.

---

# 45. Cancellation Outcome

A cancellation outcome may include:

* CancelledBeforeDispatch
* CancelledDuringExecution
* CancelledAfterExternalCompletion
* CancellationUnsupported
* CancellationTimedOut
* ExternalStateUnknown
* CleanupFailed

The final Execution state depends on policy and evidence.

---

# 46. Failure Classification

Attempt and Execution failures may use categories such as:

* InvalidInput
* AuthorizationDenied
* ApprovalRequired
* PolicyRejected
* ToolUnavailable
* WorkerUnavailable
* DependencyUnavailable
* DispatchFailure
* ProcessFailure
* NetworkFailure
* Timeout
* ResourceExhausted
* InvalidOutput
* MissingArtifact
* IntegrityFailure
* VerificationFailure
* Conflict
* TransientFailure
* PermanentFailure
* ExternalStateUnknown
* CancellationFailure
* RecoveryFailure
* Unknown

---

# 47. Failure Record

A failure record includes:

* Failure ID
* category
* summary
* detail reference
* retryable observation
* external-state classification
* occurred timestamp
* Tool ID
* Tool Invocation ID
* worker
* exit code where applicable
* provider error code where applicable
* artifact references
* policy version

Sensitive data is referenced or redacted.

---

# 48. Failure Rules

* failure category is explicit.
* provider-specific error is normalized.
* cancellation is not failure.
* timeout is not always permanent failure.
* authorization denial is not retryable without changed authorization.
* approval requirement is not Tool failure.
* unknown external state is distinct.
* failure evidence is immutable.
* retry decision does not rewrite failure.

---

# 49. Result Model

An Attempt may produce a candidate result.

An Execution produces one accepted final result.

## 49.1 Candidate Result

May include:

* normalized output
* artifact references
* external references
* exit status
* verification requirements
* warnings
* metrics
* completion timestamp

## 49.2 Accepted Result

Includes:

* Execution ID
* accepted Attempt ID
* capability
* result type
* result summary
* artifact references
* external references
* validation records
* accepted timestamp
* acceptance policy version

---

# 50. Result Rules

* Tool output is untrusted.
* candidate result is immutable.
* accepted result belongs to one Attempt.
* large content is stored by reference.
* secret values are prohibited.
* result classification is preserved.
* result acceptance is explicit.
* a later conflicting result does not silently replace the accepted result.

---

# 51. Result Validation

Validation may include:

* schema validation
* exit-code interpretation
* required field checks
* artifact existence
* artifact hash
* file syntax
* build output
* test result
* image dimensions
* comparison threshold
* commit hash
* remote branch hash
* provider response structure

## 51.1 Validation Outcome

* Valid
* Invalid
* Incomplete
* RequiresExternalVerification
* RequiresHumanReview
* Unknown

---

# 52. Result Acceptance

An Execution result is accepted only when:

* the Attempt belongs to the Execution
* the Attempt is current or explicitly accepted
* capability matches
* required validation passes
* required artifacts exist
* required external state is confirmed
* cancellation policy permits acceptance
* classification is valid
* no conflicting accepted result exists

---

# 53. External-State Model

External state may be classified as:

| State                | Meaning                                             |
| -------------------- | --------------------------------------------------- |
| `NotApplicable`      | No external side effect exists                      |
| `NotStarted`         | External operation did not begin                    |
| `InProgress`         | External operation is still active                  |
| `ConfirmedSucceeded` | External system confirms success                    |
| `ConfirmedFailed`    | External system confirms failure                    |
| `Inconsistent`       | Observed external state conflicts with expectations |
| `Unknown`            | Outcome cannot be determined                        |

---

# 54. External Operation Reference

An external operation reference may include:

* operation type
* external system
* request ID
* process ID
* worker operation ID
* repository
* branch
* commit hash
* file path
* provider request ID
* application document ID
* started timestamp

This reference supports recovery and verification.

---

# 55. Unknown External State

Unknown state is required when Agent09 lacks enough evidence to decide.

## 55.1 Common Causes

* network disconnect after request submission
* process crash after side effect
* remote Worker loss
* Host crash before result persistence
* external API timeout
* application save uncertainty
* incomplete log
* unavailable external system

## 55.2 Unknown-State Rules

* do not report success.
* do not report failure without evidence.
* do not blindly retry non-idempotent operation.
* preserve request identity.
* inspect authoritative external state.
* escalate to Human review when inspection cannot resolve.
* preserve all observations.

---

# 56. External-State Verification

Verification may query:

* Git log
* Git remote branch
* filesystem hash
* PowerPoint file metadata
* process state
* Build System result
* provider request status
* worker operation status
* artifact store

## 56.1 Verification Record

* Verification ID
* method
* target
* expected state
* observed state
* evidence
* timestamp
* actor or component
* result

---

# 57. Git Commit Verification

Commit success may require:

* commit hash exists
* commit belongs to expected repository
* expected files or tree are present
* author and message meet policy where required
* working tree state is acceptable

A zero exit code alone may be insufficient.

---

# 58. Git Push Verification

Push success may require:

* remote branch exists
* remote branch points to expected commit
* expected remote is used
* protected branch approval is valid
* local and remote references match

Connection loss after push produces unknown state until remote inspection.

---

# 59. File Write Verification

File write success may require:

* file exists
* expected path is used
* expected size or content hash matches
* permissions are acceptable
* atomic replacement succeeded
* no unrelated file was modified

---

# 60. Build Verification

Build success may require:

* expected exit status
* expected output artifact
* artifact integrity
* no required test failure
* no prohibited warning under policy
* correct configuration and target

---

# 61. Screenshot Verification

Screenshot success may require:

* artifact exists
* media type is valid
* dimensions are valid
* capture target metadata exists
* classification is assigned
* artifact hash exists

---

# 62. Retry Model

Retry creates a new Attempt within the same Execution.

## 62.1 Retry Inputs

* failure category
* Attempt count
* maximum Attempts
* idempotency
* external-state classification
* Tool health
* worker health
* timeout
* cancellation
* approval validity
* retry delay
* Task constraints
* Workflow policy

## 62.2 Retry Decisions

* RetrySameTool
* RetryAlternativeTool
* RetryAlternativeWorker
* VerifyExternalState
* Recover
* AwaitApproval
* AwaitInput
* Replan
* Fail
* HumanReview

---

# 63. Retry Invariants

1. Retry creates a new Attempt.
2. Attempt number increases.
3. previous Attempt remains terminal and immutable.
4. no active Attempt exists before retry.
5. cancellation prevents retry.
6. retry limit is enforced.
7. retry delay is enforced.
8. approval is reevaluated.
9. non-idempotent unknown state is inspected first.
10. material capability change requires Workflow decision.

---

# 64. Retry Limit

Retry limit may be defined by:

* Plan
* Workflow policy
* capability policy
* Tool policy
* project policy
* failure category
* Human decision

The effective limit is the most restrictive applicable limit unless explicit policy says otherwise.

---

# 65. Retry Delay and Backoff

Retry timing may use:

* immediate retry
* fixed delay
* exponential backoff
* provider-specified retry time
* scheduled Human time
* resource-availability trigger

The Domain stores:

* earliest retry time
* retry reason
* policy version

The scheduler performs actual wake-up.

---

# 66. Tool Change Between Attempts

A later Attempt may use another Tool implementation when:

* capability semantics remain compatible
* authorization permits
* project policy permits
* prior external state is safe
* required trust level is met
* Workflow policy allows substitution

Tool change history is preserved.

---

# 67. Worker Change Between Attempts

A later Attempt may use another worker when:

* required platform is supported
* repository or artifact access is valid
* worker is trusted
* external state is safe
* operation semantics remain compatible

Desktop application state may prevent safe worker substitution.

---

# 68. Idempotency Model

Each execution operation is classified as:

* Idempotent
* ConditionallyIdempotent
* NonIdempotent
* Unknown

## 68.1 Idempotent Examples

* repository status
* read file
* search Knowledge
* compare images

## 68.2 Conditionally Idempotent Examples

* build in clean workspace
* create deterministic artifact
* export presentation to fixed temporary path
* update derived index

## 68.3 Non-Idempotent Examples

* create Git commit
* push branch
* send external notification
* delete file
* overwrite Human document
* publish package

---

# 69. Idempotency Rules

* classification is explicit before dispatch.
* classification informs timeout and retry.
* Tool declaration is validated against capability policy.
* unknown classification is treated conservatively.
* idempotency key does not make all operations inherently idempotent.
* external verification remains required for non-idempotent operations.

---

# 70. Recovery Model

Execution recovery may be required after:

* Host restart
* worker restart
* Tool crash
* network failure
* timeout
* duplicate dispatch
* missing result
* artifact corruption
* repository conflict
* unknown external state

## 70.1 Recovery Strategies

* AttachExistingInvocation
* InspectExternalState
* ResumeInvocation
* CancelAndRetry
* RepairInput
* RestoreWorkspace
* SelectAlternativeTool
* SelectAlternativeWorker
* ValidateLateResult
* Compensate
* Suspend
* RequestHumanReview
* Fail

---

# 71. Recovery Record

A recovery record includes:

* Recovery ID
* Execution ID
* Attempt ID
* trigger
* selected strategy
* rationale
* approval requirement
* started timestamp
* completed timestamp
* result
* evidence references

---

# 72. Recovery Invariants

1. recovery history is immutable.
2. recovery does not erase Attempt history.
3. external-state inspection precedes unsafe retry.
4. active duplicate invocation is not created knowingly.
5. recovery respects cancellation.
6. recovery respects approval.
7. recovery does not broaden capability scope silently.
8. material input change is explicit.
9. recovery result is validated.
10. unresolved uncertainty remains visible.

---

# 73. Compensation

Compensation may be coordinated when an Attempt produced an undesirable side effect.

Examples:

* remove temporary file
* delete temporary branch
* restore backup
* close application
* revert generated change

## 73.1 Compensation Boundary

Compensation is normally modeled as:

* a separate Workflow Step
* a separate Execution
* an approved Tool capability

It is not hidden inside the failed Attempt unless the capability contract explicitly includes atomic cleanup semantics.

---

# 74. Execution Suspension

Execution suspension may be requested because of:

* Workflow suspension
* Host shutdown
* maintenance
* security review
* resource pressure
* Human pause
* external uncertainty

Suspension may not be technically supported by every Tool.

When unsupported, the Execution may need cancellation or safe completion.

---

# 75. Execution Resumption

Resumption requires reevaluation of:

* input validity
* Tool availability
* worker availability
* approval
* authorization
* timeout
* external state
* cancellation
* retry policy

Resumption may:

* continue an existing Attempt
* start recovery
* return to `Ready`
* fail if state is no longer valid

---

# 76. Execution Supersession

An Execution may be superseded when:

* Workflow Step is replaced
* Plan changes materially
* another Execution is accepted
* recovery requires a newly modeled capability
* old Execution result is no longer relevant

Supersession does not erase external side effects.

---

# 77. Execution Commands

Baseline Execution commands include:

* CreateExecution
* PrepareExecution
* MarkExecutionReady
* StartExecutionAttempt
* RecordToolResolution
* AttachToolInvocation
* RecordAttemptStarted
* RecordAttemptProgress
* RecordAttemptResult
* MarkExecutionAwaitingResult
* MarkExecutionAwaitingVerification
* RecordVerificationResult
* AcceptExecutionResult
* RecordAttemptFailure
* RecordAttemptTimeout
* ScheduleExecutionRetry
* StartExecutionRecovery
* RecordExternalState
* SuspendExecution
* ResumeExecution
* RequestExecutionCancellation
* CompleteExecutionCancellation
* FailExecution
* MarkExecutionUnknown
* SupersedeExecution
* ArchiveExecution

---

# 78. CreateExecution Command

## 78.1 Inputs

* Task ID
* Workflow ID
* Workflow Step ID
* Plan ID
* Plan version
* capability requirement
* timeout policy
* retry policy
* input references
* correlation
* idempotency key

## 78.2 Preconditions

* Workflow Step is eligible.
* no conflicting Execution exists.
* actor or system identity is authorized.
* capability is valid.
* input references are allowed.

## 78.3 Result

* Execution created in `Created`
* ExecutionCreated Event
* version assigned

---

# 79. PrepareExecution Command

## 79.1 Preconditions

* Execution is `Created` or preparation-retry eligible
* expected version matches
* cancellation not requested

## 79.2 Preparation

* validate inputs
* validate artifacts
* validate authorization
* validate approval
* determine timeout
* determine idempotency
* validate platform constraints

## 79.3 Result

* `Ready`
* `Suspended`
* `Failed`

---

# 80. StartExecutionAttempt Command

## 80.1 Preconditions

* Execution is `Ready`
* no active Attempt exists
* retry delay elapsed
* retry limit allows
* cancellation not requested
* external state permits
* expected version matches

## 80.2 Result

* new Attempt created
* Attempt number incremented
* Execution becomes `Starting`
* ExecutionAttemptCreated Event

---

# 81. RecordToolResolution Command

## 81.1 Inputs

* Attempt ID
* Tool ID
* Tool version
* capability version
* worker
* trust
* health observation
* resolution rationale

## 81.2 Validation

* Attempt belongs to Execution
* capability matches
* Tool is authorized
* Tool state allows use
* result is not stale

---

# 82. AttachToolInvocation Command

## 82.1 Preconditions

* Attempt is dispatching
* Tool Invocation belongs to Attempt
* idempotency key matches
* no conflicting invocation exists
* expected version matches

## 82.2 Result

* Tool Invocation reference stored
* Attempt becomes `Running`
* Execution becomes `Running`

---

# 83. RecordAttemptProgress Command

## 83.1 Rules

* Attempt must be active.
* progress timestamp must be valid.
* stale progress may be ignored.
* secret values are prohibited.
* progress does not alter terminal outcome.
* duplicate progress is tolerated.

---

# 84. RecordAttemptResult Command

## 84.1 Inputs

* Attempt ID
* Tool Invocation ID
* candidate result
* artifacts
* external references
* completion timestamp
* observed Tool state

## 84.2 Validation

* Attempt belongs to Execution.
* Tool Invocation matches.
* duplicate result is handled.
* late result is classified.
* candidate result schema is valid.

## 84.3 Outcomes

* await verification
* succeed
* retry evaluation
* recovery
* unknown
* fail

---

# 85. RecordAttemptTimeout Command

## 85.1 Preconditions

* Attempt is active
* deadline passed
* timeout not already recorded

## 85.2 Result

* Attempt becomes `TimedOut`
* cancellation may be requested
* external state is evaluated
* Execution may become `RetryPending`, `Recovering`, `Unknown`, or `Failed`

---

# 86. RecordVerificationResult Command

## 86.1 Inputs

* Verification ID
* method
* target
* observed state
* evidence
* result

## 86.2 Outcomes

* accept result
* retry
* recover
* unknown
* fail
* Human review

---

# 87. AcceptExecutionResult Command

## 87.1 Preconditions

* candidate result exists
* validation passed
* required artifacts exist
* external state confirmed where required
* Attempt belongs to Execution
* no conflicting accepted result exists
* expected version matches

## 87.2 Result

* Execution becomes `Succeeded`
* accepted result stored
* Attempt becomes `Succeeded`
* ExecutionSucceeded Event

---

# 88. ScheduleExecutionRetry Command

## 88.1 Preconditions

* retry policy permits
* no active Attempt exists
* cancellation not requested
* external state safe
* retry limit not exhausted
* expected version matches

## 88.2 Result

* Execution becomes `RetryPending`
* next Attempt number reserved logically
* earliest retry time stored
* ExecutionRetryScheduled Event

---

# 89. StartExecutionRecovery Command

## 89.1 Preconditions

* recovery is required
* recovery strategy exists
* approval exists where required
* expected version matches

## 89.2 Result

* Execution becomes `Recovering`
* recovery record created
* ExecutionRecoveryStarted Event

---

# 90. RequestExecutionCancellation Command

## 90.1 Preconditions

* Execution is nonterminal
* actor or cause authorized
* expected version matches

## 90.2 Result

* cancellation intent stored
* Execution becomes `Cancelling`
* active Tool Invocation cancellation requested
* ExecutionCancellationRequested Event

---

# 91. MarkExecutionUnknown Command

## 91.1 Preconditions

* external outcome cannot be determined
* evidence of uncertainty exists
* expected version matches

## 91.2 Result

* Execution becomes `Unknown`
* external operation reference preserved
* retry blocked
* ExecutionStateBecameUnknown Event

---

# 92. FailExecution Command

## 92.1 Preconditions

* failure policy returns terminal failure
* no accepted result exists
* evidence exists
* expected version matches

## 92.2 Result

* Execution becomes `Failed`
* failure outcome stored
* ExecutionFailed Event

---

# 93. SupersedeExecution Command

## 93.1 Preconditions

* replacement reference or Workflow supersession exists
* active operations are classified
* expected version matches

## 93.2 Result

* Execution becomes `Superseded`
* replacement reference stored
* ExecutionSuperseded Event

---

# 94. Execution Queries

Baseline queries include:

* GetExecution
* GetExecutionState
* GetExecutionHistory
* GetExecutionAttempts
* GetActiveAttempt
* GetExecutionInput
* GetToolResolutionHistory
* GetToolInvocationReferences
* GetExecutionProgress
* GetExecutionResult
* GetExecutionFailure
* GetExecutionVerification
* GetExecutionExternalState
* GetRetryPendingExecutions
* GetRecoveringExecutions
* GetUnknownExecutions
* GetExecutionsByWorkflowStep
* GetExecutionsByWorkflow
* GetExecutionsByTask

---

# 95. Execution Read Models

Possible read models:

* Execution Summary
* Execution Detail
* Attempt Timeline
* Active Invocation View
* Retry View
* Recovery View
* External-State View
* Verification View
* Artifact View
* Failure Summary
* Worker View

Read models may be eventually consistent.

---

# 96. Execution Domain Events

Baseline Execution Events include:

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

---

# 97. Execution Event Envelope

Each Execution Event includes:

* Event ID
* Event type
* Event version
* Execution ID
* Execution version
* Attempt ID where applicable
* Task ID
* Workflow ID
* Workflow Step ID
* Plan ID
* Plan version
* occurred timestamp
* actor or component identity
* correlation ID
* causation ID
* classification
* payload

Secret values are prohibited.

---

# 98. ExecutionCreated Event

May include:

* Execution ID
* Workflow Step ID
* capability
* initial state
* timeout policy reference
* retry policy reference
* creation timestamp

It does not include secret values or full large input content.

---

# 99. ExecutionAttemptCreated Event

May include:

* Execution ID
* Attempt ID
* Attempt number
* capability
* created timestamp
* retry reason reference
* previous Attempt reference

---

# 100. ExecutionSucceeded Event

May include:

* Execution ID
* accepted Attempt ID
* capability
* result summary
* artifact references
* external references
* verification summary
* completion timestamp

---

# 101. ExecutionFailed Event

May include:

* Execution ID
* final Attempt ID
* failure category
* failure summary
* retry count
* recovery summary
* evidence references
* failure timestamp

---

# 102. ExecutionStateBecameUnknown Event

May include:

* Execution ID
* Attempt ID
* external system
* external operation reference
* uncertainty reason
* observed timestamp
* recommended recovery

It must not expose credentials.

---

# 103. Correlation and Causation

Typical chain:

```text id="exe004"
DispatchStep Command
    |
    v
CreateExecution Command
    |
    v
ExecutionCreated Event
    |
    v
StartExecutionAttempt Command
    |
    v
ExecutionAttemptCreated Event
    |
    v
AttachToolInvocation Command
```

Correlation groups the Task activity.

Causation identifies the immediate trigger.

---

# 104. Execution Version

The Execution uses optimistic concurrency.

The version increments for:

* Execution state transition
* Attempt creation
* Attempt state transition
* Tool resolution
* Tool Invocation attachment
* cancellation intent
* timeout observation
* retry schedule
* recovery decision
* external-state observation
* result acceptance
* terminal outcome

---

# 105. Concurrency Scenarios

Concurrency risks include:

* two dispatchers create Attempt 1
* cancellation arrives during Tool resolution
* timeout and success arrive together
* retry scheduled while late result arrives
* worker sends duplicate result
* Host restart creates duplicate Tool Invocation
* verification succeeds after supersession
* recovery and Tool completion race
* two components accept conflicting results

---

# 106. Concurrency Controls

Controls include:

* expected Execution version
* unique Attempt number
* one-active-Attempt invariant
* dispatch idempotency key
* Tool Invocation uniqueness
* duplicate result detection
* accepted-result uniqueness
* lease
* outbox
* inbox deduplication
* atomic transition

---

# 107. Execution Ownership Lease

A distributed Execution Engine may use an ownership lease.

The lease includes:

* Execution ID
* owner instance
* lease ID
* acquired timestamp
* expiration
* renewal timestamp

## 107.1 Lease Rules

* only current owner coordinates new mutations.
* lease loss stops new dispatch.
* active Tool Invocation may continue.
* new owner performs recovery.
* lease expiration does not imply failure.
* Domain state remains authoritative.

---

# 108. Attempt Dispatch Lease

A short-lived dispatch lease may protect Tool Invocation creation.

It is scoped to:

* one Execution
* one Attempt
* one dispatch
* one owner
* one bounded period

---

# 109. Duplicate Result Handling

A duplicate result may be:

* identical
* semantically equivalent
* stale
* conflicting

## 109.1 Rules

* identical duplicate is acknowledged.
* stale duplicate is preserved but ignored for state.
* conflicting terminal result triggers reconciliation.
* accepted result is not silently replaced.
* audit may be required.

---

# 110. Late Result Handling

A result is late when it arrives after:

* timeout
* cancellation
* retry
* supersession
* unknown-state transition
* Host recovery

## 110.1 Late-Result Decisions

* Accept
* UseAsVerificationEvidence
* IgnoreAsStale
* MarkConflict
* RequireHumanReview
* TriggerCompensation

The decision is explicit.

---

# 111. Transaction Boundary

An Execution mutation transaction should normally include:

* Execution state update
* Attempt state update where applicable
* Execution version update
* transition record
* outbox Event

Example:

```text id="exe005"
Attempt: Running -> TimedOut
+
Execution: Running -> Recovering
+
Failure Observation
+
Execution Version Increment
+
Outbox Events
```

Tool Invocation state remains in its own Aggregate.

---

# 112. Execution Persistence

Execution persistence must preserve:

* Execution identity
* Workflow and Step references
* capability
* current state
* Attempt history
* Tool resolution history
* Tool Invocation references
* timeout policy
* retry policy
* cancellation intent
* failures
* candidate results
* accepted result
* external-state observations
* verification records
* recovery history
* version
* transition history

---

# 113. Execution Repository Port

The Application Layer may depend on an Execution Repository port supporting logical operations such as:

* load Execution
* save Execution
* check version
* append transition
* search active Executions
* search retry-due Executions
* search unknown Executions
* search recoverable Executions
* acquire ownership lease
* release ownership lease
* store outbox Event atomically

Exact contracts belong to later Specifications.

---

# 114. Recovery After Host Restart

After restart, the Execution Engine inspects nonterminal Executions.

## 114.1 Recovery Inputs

* Execution state
* active Attempt
* Tool Invocation reference
* dispatch idempotency key
* worker identity
* external operation reference
* retry schedule
* cancellation intent
* ownership lease
* last transition
* shutdown record

## 114.2 Recovery Outcomes

* attach existing invocation
* resume result collection
* verify external state
* schedule retry
* enter recovery
* remain suspended
* continue cancellation
* mark unknown
* fail
* request Human review

---

# 115. Recovery by State

## 115.1 Starting

Determine whether Tool Invocation was created.

## 115.2 Running

Query Tool Invocation or worker.

## 115.3 AwaitingResult

Resume result collection or inspect external operation.

## 115.4 AwaitingVerification

Resume verification.

## 115.5 RetryPending

Reevaluate retry time and policy.

## 115.6 Cancelling

Resume cancellation and inspect side effects.

## 115.7 Unknown

Attempt authoritative external verification.

---

# 116. Worker Disconnect

When a worker disconnects:

* worker loss is recorded
* Tool Invocation state is inspected where possible
* Attempt may remain running briefly under policy
* heartbeat staleness is considered
* non-idempotent side effect is not retried blindly
* Execution may enter `Recovering` or `Unknown`

---

# 117. Process Crash

A local process crash may produce:

* confirmed failure
* partial artifact
* unknown external side effect
* recoverable workspace
* orphan process

The Execution records the observed outcome rather than inferring from process disappearance alone.

---

# 118. Host Shutdown

During graceful shutdown:

* no new Attempts start
* active state is persisted
* Tool cancellation or safe continuation policy is applied
* ownership leases are released
* external operation references are preserved
* shutdown does not imply failure

---

# 119. Execution and Workflow

The Workflow owns:

* Step readiness
* whether an Execution may be created
* whether the result satisfies the Step
* retry or recovery coordination at Step level

The Execution owns:

* Attempt lifecycle
* Tool Invocation association
* timeout
* cancellation
* candidate result
* accepted Execution result
* external-state classification

The Execution does not modify Workflow Step state directly.

---

# 120. Execution and Tool Host

The Tool Host owns:

* Tool registration
* Tool health
* capability resolution
* Tool Invocation lifecycle
* Tool isolation

The Execution records:

* resolution observation
* Tool Invocation reference
* normalized result observation
* external reference

---

# 121. Execution and Artifact

An Execution may consume or produce Artifacts.

The Execution stores Artifact IDs.

The Artifact Aggregate owns:

* artifact identity
* content hash
* location
* media type
* classification
* integrity
* retention

---

# 122. Execution and Approval

Execution preparation may observe approval validity.

The Approval Aggregate owns approval state.

The Execution cannot grant approval.

Expired or revoked approval may:

* prevent Attempt start
* suspend Execution
* request Workflow reevaluation

---

# 123. Execution and Security

Security controls include:

* project scope
* repository scope
* capability authorization
* Tool trust
* worker trust
* path validation
* network policy
* secret references
* approval validation
* protected branch rules
* audit
* classified artifacts

---

# 124. Execution Authorization

Authorization may be required for:

* Execution creation
* Attempt start
* Tool resolution
* process execution
* filesystem write
* network access
* protected branch operation
* Frontier disclosure
* destructive action
* retry after scope change
* recovery
* compensation
* cancellation override

---

# 125. Secret Handling

Execution data may store:

* secret reference
* secret purpose
* secret provider
* secret scope

Execution data must not store:

* password
* API token
* private key
* raw credential
* secret environment value

Tool adapters receive scoped secrets only at runtime.

---

# 126. Execution Audit

Audit-worthy operations include:

* protected branch attempt
* destructive capability
* external disclosure
* secret access policy
* privileged process execution
* remote worker invocation
* manual retry override
* unknown-state resolution
* compensation
* administrative cancellation
* result acceptance override

---

# 127. Execution Privacy

Execution records should avoid embedding:

* full source code
* full command output
* screenshots
* credentials
* full prompts
* personal data

Large or sensitive output is stored as a classified Artifact.

---

# 128. Execution Retention

Retention includes:

* Execution state
* Attempt history
* Tool references
* failure history
* result
* artifact references
* verification
* external-state observations
* recovery
* transition history

Exact duration belongs to policy.

---

# 129. Execution Deletion

Hard deletion is exceptional.

Preferred alternatives:

* archival
* tombstone
* restricted access
* anonymization

Deletion must preserve Workflow and Task traceability where required.

---

# 130. Execution Preparation Policy

An Execution Preparation Policy evaluates:

* input validity
* artifact validity
* authorization
* approval
* capability
* platform
* timeout
* idempotency
* classification
* cancellation

It returns:

* Ready
* Invalid
* AwaitingApproval
* Blocked
* Suspended
* Failed

---

# 131. Attempt Start Policy

An Attempt Start Policy evaluates:

* Execution state
* active Attempt
* retry timing
* retry limit
* external state
* authorization
* approval
* Tool availability
* cancellation

---

# 132. Result Validation Policy

A Result Validation Policy evaluates:

* capability result schema
* artifact requirements
* external references
* output integrity
* acceptance criteria
* classification
* warnings
* verification need

---

# 133. Retry Policy

An Execution Retry Policy evaluates:

* failure category
* idempotency
* Attempt count
* external state
* Tool alternatives
* worker alternatives
* retry delay
* authorization
* approval
* cancellation

---

# 134. Recovery Policy

An Execution Recovery Policy may return:

* AttachExistingInvocation
* InspectExternalState
* Resume
* Retry
* AlternativeTool
* AlternativeWorker
* RepairInput
* RepairWorkspace
* Compensate
* Suspend
* Replan
* Fail
* HumanReview

---

# 135. Cancellation Policy

An Execution Cancellation Policy evaluates:

* current state
* Tool cancellation support
* active side effect
* external-state certainty
* cleanup requirement
* force permission
* timeout

---

# 136. Result Acceptance Policy

A Result Acceptance Policy returns:

* Accept
* Reject
* AwaitVerification
* Retry
* Recover
* Unknown
* HumanReview

It includes rationale and policy version.

---

# 137. Domain Service Boundaries

Execution Domain Services may depend on:

* Execution entities
* Attempt entities
* policy inputs
* failure classifications
* idempotency
* external-state observations
* abstract time

They do not depend on:

* database SDK
* Tool implementation
* operating-system process
* HTTP client
* AI provider
* Event Bus implementation
* UI

---

# 138. Execution Error Model

Execution-specific errors may include:

* ExecutionNotFound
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
* ExecutionExternalStateUnknown
* ExecutionResultInvalid
* ExecutionArtifactMissing
* ExecutionVerificationFailed
* ExecutionAcceptedResultConflict

Exact contracts belong to API Specifications.

---

# 139. Execution Invariants

The following Execution invariants are mandatory.

1. One Execution belongs to one Workflow Step.
2. Execution ID is stable.
3. capability requirement is preserved.
4. Attempt numbers are monotonic.
5. Attempt numbers are never reused.
6. one Execution has at most one active Attempt.
7. retry creates a new Attempt.
8. terminal Attempt is immutable.
9. Tool Invocation belongs to one Attempt.
10. Tool output is untrusted.
11. accepted result requires validation.
12. required artifacts must exist.
13. required external state must be confirmed.
14. unknown external state is explicit.
15. non-idempotent unknown operation is not retried blindly.
16. cancellation is distinct from timeout.
17. cancellation is distinct from failure.
18. stale result does not overwrite current state.
19. accepted result is not silently replaced.
20. Execution does not mutate Workflow state.
21. Execution does not own Tool state.
22. secret values are prohibited.
23. transition history is immutable.
24. Human authority remains final.

---

# 140. Attempt Invariants

1. Attempt belongs to one Execution.
2. Attempt ID is stable.
3. Attempt number is unique within Execution.
4. Attempt input snapshot is immutable.
5. Tool resolution history is preserved.
6. active Attempt has at most one primary Tool Invocation.
7. terminal Attempt cannot restart.
8. timeout is recorded once.
9. cancellation intent is durable.
10. failure evidence is preserved.
11. late result is reconciled.
12. provider-specific output is normalized.

---

# 141. Result Invariants

1. Candidate result belongs to one Attempt.
2. accepted result belongs to one Execution.
3. accepted result references the accepted Attempt.
4. result classification is explicit.
5. large content is referenced.
6. secret values are excluded.
7. validation history is preserved.
8. external references are preserved.
9. conflicting accepted results are prohibited.
10. success requires an accepted result.

---

# 142. Unknown-State Invariants

1. unknown is not success.
2. unknown is not confirmed failure.
3. external operation identity is preserved.
4. retry is blocked when unsafe.
5. recovery is required.
6. verification evidence is preserved.
7. Human review may be required.
8. unknown state remains visible to Workflow.
9. late result is evaluated.
10. resolution transition is explicit.

---

# 143. Example: Successful File Generation

```text id="exe006"
Execution Created
    |
    v
Preparing
    |
    v
Ready
    |
    v
Attempt 1 Created
    |
    v
File Tool Resolved
    |
    v
Tool Invocation Running
    |
    v
Candidate Result
    |
    v
Verify File Exists and Hash
    |
    v
Execution Succeeded
```

---

# 144. Example: Build Retry

```text id="exe007"
Attempt 1 Running
    |
    v
Transient Package Feed Failure
    |
    v
Attempt 1 Failed
    |
    v
Retry Policy Allows
    |
    v
Execution RetryPending
    |
    v
Attempt 2
    |
    v
Build Succeeds
    |
    v
Artifact Verified
    |
    v
Execution Succeeded
```

---

# 145. Example: Git Push Unknown State

```text id="exe008"
Attempt 1
    |
    v
Git Push Sent
    |
    v
Connection Lost
    |
    v
Attempt Unknown
    |
    v
Execution Unknown
    |
    v
Inspect Remote Branch
    |
    +--> Expected Commit Found
    |       |
    |       v
    |   Execution Succeeded
    |
    +--> Expected Commit Missing
            |
            v
        Retry Evaluation
```

---

# 146. Example: Timeout with Idempotent Operation

```text id="exe009"
Repository Status Attempt
    |
    v
Timeout
    |
    v
Attempt TimedOut
    |
    v
Operation Classified Idempotent
    |
    v
RetryPending
    |
    v
New Attempt
```

---

# 147. Example: Timeout with Non-Idempotent Operation

```text id="exe010"
Create Commit Attempt
    |
    v
Timeout During Result Collection
    |
    v
External State Unknown
    |
    v
Inspect Git HEAD and Log
    |
    +--> Commit Exists -> Verify and Succeed
    |
    +--> Commit Missing -> Retry Evaluation
```

---

# 148. Example: Cancellation

```text id="exe011"
Execution Running
    |
    v
Workflow Requests Cancellation
    |
    v
Execution Cancelling
    |
    v
Tool Cancellation Requested
    |
    +--> Tool Stops -> Execution Cancelled
    |
    +--> Tool Cannot Confirm -> Execution Unknown
```

---

# 149. Example: Alternative Tool

```text id="exe012"
Attempt 1 Uses Tool A
    |
    v
Tool A Permanently Unavailable
    |
    v
Retry Policy Allows Alternative
    |
    v
Attempt 2 Uses Tool B
    |
    v
Compatible Result Validated
    |
    v
Execution Succeeded
```

---

# 150. Example: Worker Disconnect

```text id="exe013"
Remote Worker Attempt Running
    |
    v
Worker Disconnects
    |
    v
Heartbeat Expires
    |
    v
Execution Recovering
    |
    v
Query Worker Operation ID
    |
    +--> Operation Completed
    |
    +--> Operation Running
    |
    +--> Operation Missing
    |
    +--> State Unknown
```

---

# 151. Example: Late Result After Retry

```text id="exe014"
Attempt 1 TimedOut
    |
    v
Attempt 2 Started
    |
    v
Late Success from Attempt 1 Arrives
    |
    v
Reconciliation
    |
    +--> Use as Evidence
    +--> Cancel Attempt 2 if Safe
    +--> Mark Conflict
    +--> Human Review
```

The late result does not silently replace current state.

---

# 152. Example: PowerPoint Save Uncertainty

```text id="exe015"
PowerPoint Save Attempt
    |
    v
Application Crashes
    |
    v
Save Outcome Unknown
    |
    v
Inspect File Timestamp and Hash
    |
    +--> Expected File Confirmed
    |
    +--> Old File Confirmed
    |
    +--> Corrupted File
    |
    +--> State Unknown
```

---

# 153. Domain Test Scenarios

Required Execution tests should cover:

* create Execution
* prepare valid Execution
* reject invalid input
* start Attempt 1
* reject concurrent active Attempt
* attach Tool Invocation
* record progress
* accept valid result
* require verification
* reject missing artifact
* record timeout
* retry idempotent operation
* block retry for unknown non-idempotent state
* create Attempt 2
* preserve Attempt 1
* cancel before dispatch
* cancel during execution
* handle unsupported cancellation
* mark unknown
* resolve unknown to success
* resolve unknown to failure
* recover after Host restart
* attach existing Tool Invocation
* reject stale result
* handle duplicate result
* reconcile late result
* switch Tool between Attempts
* enforce retry limit
* suspend and resume
* supersede Execution
* archive terminal Execution
* reject stale version

---

# 154. Architecture Tests

Architecture tests should verify:

* Execution Domain does not reference Tool implementations.
* Execution Domain does not invoke operating-system processes.
* Execution Domain does not access storage directly.
* Execution does not mutate Workflow state.
* Execution references capability contracts.
* Tool SDK types do not appear in Execution contracts.
* external provider errors are normalized.
* secret types do not appear in Execution data.
* one-active-Attempt invariant is enforced.

---

# 155. Persistence Tests

Persistence tests should verify:

* Execution round trip
* Attempt history
* Tool resolution observations
* Tool Invocation references
* timeout state
* cancellation intent
* retry schedule
* unknown state
* verification records
* accepted result
* failure outcome
* version conflict
* transition history
* outbox atomicity
* ownership lease

---

# 156. Security Tests

Security tests should verify:

* unauthorized Execution creation denied
* unauthorized Tool resolution rejected
* untrusted worker rejected
* protected branch approval required
* secret values excluded
* path scope enforced
* network scope enforced
* privileged retry audited
* unknown external state cannot be forced to success
* result acceptance override requires authority

---

# 157. Recovery Tests

Recovery tests should verify:

* restart in `Starting`
* restart in `Running`
* restart in `AwaitingResult`
* restart in `AwaitingVerification`
* restart in `Cancelling`
* worker disconnect
* duplicate dispatch
* missing Tool Invocation reference
* late success
* timeout with external side effect
* Git push unknown state
* file-save uncertainty
* lease loss

---

# 158. Migration Considerations

Execution schema evolution must preserve:

* Execution ID
* Workflow and Step references
* capability
* current state
* Attempt IDs
* Attempt numbers
* Attempt states
* Tool Invocation references
* external operation references
* timeout history
* retry history
* cancellation history
* failure history
* result
* verification
* unknown-state history
* version

Historical state meaning must not be reinterpreted silently.

---

# 159. Compatibility Considerations

Compatibility applies to:

* Execution state names
* Attempt state names
* failure categories
* external-state categories
* Event schemas
* command contracts
* query projections
* result formats
* retry decisions
* recovery strategies
* idempotency classifications

Changed meanings are breaking changes.

---

# 160. Initial Implementation Baseline

The initial implementation should provide:

* Execution Aggregate
* Execution Attempt Entity
* Execution ID
* Workflow Step reference
* capability requirement
* Execution states
* Attempt states
* prepared input reference
* Tool resolution observation
* Tool Invocation reference
* progress
* timeout
* cancellation
* failure classification
* candidate result
* result validation
* accepted result
* retry
* recovery
* unknown external state
* optimistic concurrency
* transition history
* Execution Events
* Execution Repository port
* Domain tests

---

# 161. Future Evolution

Future Execution capabilities may include:

* resumable streaming Tools
* checkpointed Attempts
* distributed Attempt migration
* resource budgets
* CPU and GPU accounting
* execution cost tracking
* deterministic replay
* speculative Attempts
* redundant verification
* quorum result acceptance
* advanced compensation
* remote attestation
* stronger worker integrity evidence
* execution simulation

These additions must preserve Attempt history, result acceptance, and external-state safety.

---

# 162. Out of Scope

This document does not select:

* database
* ORM
* workflow engine
* scheduler
* queue
* retry library
* timeout library
* state-machine library
* Tool protocol
* process runner
* remote worker transport
* Event Bus
* serialization library
* lease product
* exact backoff formula
* exact timeout values
* exact result schema technology

Those decisions belong to Specification, Development, Deployment, or ADR documents.

---

# 163. Traceability

## 163.1 Derived From

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`

## 163.2 Referenced By

* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/`
* `docs/05-API/`
* `docs/06-Development/`
* `docs/07-ADR/`
* Execution implementation
* Execution Application Services
* Tool Host coordination
* scheduler
* persistence
* recovery services
* Execution tests
* operations monitoring

---

# 164. References

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
