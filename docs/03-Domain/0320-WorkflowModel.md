# 0320-WorkflowModel.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| ------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Workflow Model                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| Document ID  | DOM-0320                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| Version      | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Owner        | Agent09 Domain Team                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md`, `docs/02-architecture/0270-DeploymentArchitecture.md`, `docs/02-architecture/0280-ExtensionArchitecture.md`, `docs/02-architecture/0290-SecurityArchitecture.md`, `docs/03-Domain/0300-DomainOverview.md`, `docs/03-Domain/0310-TaskModel.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |

---

# 1. Purpose

This document defines the Agent09 Workflow Domain model.

It establishes:

* The Workflow Aggregate
* Workflow identity
* Workflow states
* Workflow Step states
* Plan-to-Workflow transformation
* Step dependencies
* readiness
* scheduling
* dispatch
* approval gates
* Human input gates
* execution coordination
* retry coordination
* recovery
* replanning
* suspension
* resumption
* cancellation
* completion
* failure
* compensation
* optional Steps
* parallel Steps
* concurrency
* leases
* idempotency
* Domain Events
* commands
* queries
* security
* audit
* persistence
* invariants

The Workflow Model is the authoritative Domain definition of durable orchestration within Agent09.

---

# 2. Scope

This document covers:

* Workflow creation
* Plan instantiation
* Workflow activation
* Workflow Step creation
* Step dependency graphs
* Step conditions
* Step readiness
* Step scheduling
* Step dispatch
* approval waiting
* Human input waiting
* Execution references
* Step result acceptance
* retry coordination
* recovery coordination
* Workflow suspension
* Workflow cancellation
* Workflow failure
* Workflow completion
* Workflow replacement
* Workflow archival
* Workflow transition history
* concurrency control
* scheduler ownership
* event publication
* Workflow recovery after restart

This document does not define:

* Execution Attempt internals
* Tool Invocation internals
* concrete scheduler algorithm
* concrete queue technology
* exact persistence schema
* exact API payloads
* exact distributed lock implementation
* exact Event Bus technology
* exact worker protocol
* exact retry timer implementation
* exact UI workflow visualization

Those details belong to `0330-ExecutionModel.md`, `0340-ToolModel.md`, Specification, API, Development, Deployment, and ADR documents.

---

# 3. Workflow Domain Intent

A Workflow is a durable orchestration of an approved Execution Plan.

A Workflow is not:

* the original Human intent
* a Task
* a Plan
* one Tool Invocation
* one operating-system process
* a temporary queue item
* an AI response
* an external automation script
* an Event stream
* a UI progress bar

The Workflow exists to coordinate approved work while preserving:

* Plan identity
* Plan version
* Step dependencies
* approval boundaries
* capability requirements
* active Execution references
* retry history
* recovery history
* cancellation intent
* completion evidence
* state transition history

---

# 4. Workflow Definition

A Workflow is a durable Aggregate representing the runtime orchestration of one approved Plan version for one Task.

It transforms:

```text id="wf001"
Approved Execution Plan
    |
    v
Workflow
    |
    +--> Workflow Step
    +--> Workflow Step
    +--> Workflow Step
    |
    v
Executions
```

The Workflow determines:

* which Steps exist
* which Steps depend on others
* which Steps are ready
* which Steps may run
* which Steps require approval
* which Steps succeeded
* which Steps failed
* whether retry is allowed
* whether recovery is required
* whether the Workflow can complete

---

# 5. Workflow Aggregate

## 5.1 Aggregate Root

`Workflow`

## 5.2 Aggregate Members

The Workflow Aggregate may contain:

* Workflow Step
* Workflow Dependency
* Workflow Condition
* Workflow Approval Gate
* Workflow Input Gate
* Workflow Transition
* Workflow Recovery Decision
* Workflow Cancellation Record
* Workflow Result
* Workflow Replacement Reference
* Workflow Scheduling Metadata

## 5.3 Aggregate Boundary

The Workflow Aggregate owns:

* Workflow identity
* Task reference
* Plan reference
* Plan version
* current Workflow state
* Workflow Step identities
* Workflow Step states
* dependency graph
* scheduling eligibility
* cancellation intent
* suspension state
* recovery state
* Workflow result
* Workflow version
* transition history

The Workflow Aggregate does not own:

* Task state
* Plan state
* Approval Aggregate state
* Execution state
* Execution Attempt state
* Tool Invocation state
* Tool health
* provider state
* artifact content
* external-system state

It stores references to those objects.

---

# 6. Workflow Aggregate Responsibilities

The Workflow Aggregate is responsible for:

1. Instantiating approved Plan Steps.
2. Preserving the Plan version.
3. Maintaining Step identities.
4. Maintaining the dependency graph.
5. Determining Step readiness.
6. Preventing invalid dispatch.
7. Tracking active Execution references.
8. Recording Step outcomes.
9. Coordinating approval gates.
10. Coordinating Human input gates.
11. Coordinating retry eligibility.
12. Coordinating recovery decisions.
13. Propagating cancellation intent.
14. Determining Workflow completion.
15. Determining Workflow terminal failure.
16. Preserving transition history.
17. Preserving correlation and causation.
18. Enforcing optimistic concurrency.
19. Producing Workflow Domain Events.
20. Preventing duplicate Step activation.

---

# 7. Workflow Identity

## 7.1 Workflow ID

Every Workflow has one stable Workflow ID.

The Workflow ID:

* is assigned once
* is unique
* is opaque
* remains stable across restart
* remains stable across suspension
* remains stable across retry
* remains stable across recovery
* does not change when a Tool changes
* does not change when an Execution retries

## 7.2 Plan Reference

Every Workflow references:

* one Task ID
* one Plan ID
* one Plan version

A Workflow never spans multiple Plan versions.

## 7.3 Replacement Workflow

A replacement Workflow receives a new Workflow ID.

It references the Workflow it replaces.

---

# 8. Workflow State

The baseline Workflow states are:

| State              | Meaning                                                  |
| ------------------ | -------------------------------------------------------- |
| `Created`          | Workflow Aggregate was created from a Plan               |
| `Validating`       | Workflow structure and prerequisites are being validated |
| `Ready`            | Workflow is valid and eligible to start                  |
| `Running`          | One or more Steps may be active or dispatchable          |
| `AwaitingApproval` | Required approval prevents further progress              |
| `AwaitingInput`    | Required Human or external input prevents progress       |
| `Blocked`          | A known blocker prevents progress                        |
| `Suspending`       | Suspension is being coordinated                          |
| `Suspended`        | Workflow is durably paused                               |
| `Recovering`       | Recovery actions are being evaluated or applied          |
| `Replanning`       | Existing Plan is no longer sufficient                    |
| `Cancelling`       | Cancellation is propagating                              |
| `Cancelled`        | Workflow ended by cancellation                           |
| `Failed`           | Workflow ended without satisfying required Plan Steps    |
| `Completed`        | All required completion conditions were satisfied        |
| `Superseded`       | Workflow was replaced by another Workflow                |
| `Archived`         | Terminal Workflow was removed from active views          |

---

# 9. Workflow State Categories

## 9.1 Pre-Run States

* `Created`
* `Validating`
* `Ready`

## 9.2 Active States

* `Running`
* `AwaitingApproval`
* `AwaitingInput`
* `Blocked`
* `Suspending`
* `Suspended`
* `Recovering`
* `Replanning`
* `Cancelling`

## 9.3 Terminal States

* `Cancelled`
* `Failed`
* `Completed`
* `Superseded`

## 9.4 Retention State

* `Archived`

---

# 10. Workflow Lifecycle

```text id="wf002"
Created
   |
   v
Validating
   |
   +--> Failed
   |
   v
Ready
   |
   v
Running
   |
   +--> AwaitingApproval
   |        |
   |        +--> Running
   |        +--> Blocked
   |        +--> Cancelling
   |
   +--> AwaitingInput
   |        |
   |        +--> Running
   |        +--> Blocked
   |        +--> Cancelling
   |
   +--> Blocked
   |        |
   |        +--> Running
   |        +--> Recovering
   |        +--> Suspending
   |        +--> Cancelling
   |
   +--> Suspending
   |        |
   |        +--> Suspended
   |        +--> Failed
   |
   +--> Suspended
   |        |
   |        +--> Running
   |        +--> Recovering
   |        +--> Cancelling
   |
   +--> Recovering
   |        |
   |        +--> Running
   |        +--> Replanning
   |        +--> Blocked
   |        +--> Failed
   |
   +--> Replanning
   |        |
   |        +--> Superseded
   |        +--> Blocked
   |        +--> Cancelling
   |
   +--> Cancelling
   |        |
   |        +--> Cancelled
   |        +--> Failed
   |
   +--> Completed
   +--> Failed
   +--> Superseded

Completed, Failed, Cancelled, or Superseded
   |
   v
Archived
```

---

# 11. Created State

A Workflow in `Created`:

* has identity
* references one Task
* references one Plan version
* contains instantiated Workflow Steps
* has not completed structural validation
* cannot dispatch Executions

## 11.1 Created Invariants

* Workflow ID exists.
* Task reference exists.
* Plan reference exists.
* Plan version exists.
* Step identity mapping exists.
* no Step is running.
* no Execution is active.

---

# 12. Validating State

A Workflow in `Validating` is undergoing checks such as:

* Plan approval validity
* Step identity uniqueness
* dependency acyclicity
* required capability presence
* approval-gate consistency
* condition validity
* optional-Step rules
* project compatibility
* security policy
* deployment compatibility

## 12.1 Validation Outcomes

* Valid
* Invalid
* Blocked
* ApprovalExpired
* CapabilityUnavailable
* PolicyRejected

## 12.2 Validation Invariants

* no Execution is dispatched.
* validation results are preserved.
* validation is based on the referenced Plan version.
* an invalid graph cannot become `Ready`.

---

# 13. Ready State

A Workflow in `Ready`:

* has passed validation
* has no active Execution
* may have one or more initially ready Steps
* is eligible to start

## 13.1 Ready Invariants

* Plan approval is valid where required.
* dependency graph is valid.
* required Steps exist.
* no terminal state has been entered.
* Workflow version is current.

---

# 14. Running State

A Workflow in `Running` may have Steps that are:

* ready
* queued
* dispatching
* executing
* awaiting verification
* retrying
* succeeded
* skipped
* failed

## 14.1 Running Invariants

* Workflow is not terminal.
* new dispatch follows readiness rules.
* cancellation is not finalized.
* Step dependency rules remain valid.
* each active Step has at most one active Execution unless policy explicitly permits parallel replicas.
* Workflow state changes are durable.

---

# 15. AwaitingApproval State

A Workflow enters `AwaitingApproval` when no further permitted progress can occur until approval is resolved.

Examples:

* Plan approval expired
* protected branch operation
* Frontier disclosure
* file overwrite
* destructive Tool operation
* privileged capability
* recovery action approval

## 15.1 Workflow-Level vs Step-Level Approval

A Workflow may enter `AwaitingApproval` because:

* the entire Workflow is gated
* the next critical Step is gated
* all currently ready Steps are gated

A single Step awaiting approval does not always require the whole Workflow to leave `Running` if other independent Steps may continue.

## 15.2 AwaitingApproval Invariants

* approval reference exists.
* gated Steps are not dispatched.
* approval scope is explicit.
* expired approval is invalid.
* approval state remains owned by the Approval Aggregate.
* Workflow stores only references and validity observations.

---

# 16. AwaitingInput State

A Workflow enters `AwaitingInput` when required input is missing.

Examples:

* Human decision
* missing repository reference
* unavailable baseline image
* missing target branch
* missing presentation path
* unresolved conflict choice

## 16.1 Input Gate

An Input Gate includes:

* Gate ID
* required input
* source
* affected Steps
* created timestamp
* expiration where applicable
* validation rule
* current state

## 16.2 AwaitingInput Invariants

* missing input is explicit.
* affected Steps do not dispatch.
* unrelated independent Steps may continue if policy allows.
* Human response is validated.
* Input Gate history is preserved.

---

# 17. Blocked State

A Workflow enters `Blocked` when a known condition prevents progress.

Examples:

* required Tool unavailable
* required worker unavailable
* repository lock unavailable
* dependency permanently unavailable
* storage unavailable
* security policy conflict
* unsupported platform
* unresolved external state

## 17.1 Blocker Record

A blocker includes:

* Blocker ID
* category
* description
* affected Steps
* source
* first observed timestamp
* last observed timestamp
* recovery condition
* severity

## 17.2 Blocked Invariants

* blocker is durable.
* blocker is not silently treated as failure.
* ready Steps affected by the blocker are not dispatched.
* independent unaffected Steps may continue only if policy allows.
* unblocking requires explicit reevaluation.

---

# 18. Suspending State

A Workflow enters `Suspending` while active operations are being paused, cancelled, or classified.

## 18.1 Suspension Coordination

The Workflow Engine may:

* stop new dispatch
* request active Execution suspension or cancellation
* wait for safe boundaries
* preserve external uncertainty
* persist scheduler ownership release
* record suspension reason

## 18.2 Suspending Invariants

* no new nonessential Step dispatch occurs.
* active Execution references remain visible.
* suspension is not declared complete prematurely.
* durable state is updated before scheduler ownership is released.

---

# 19. Suspended State

A Workflow in `Suspended` is durably paused.

Reasons may include:

* Human pause
* Host shutdown
* maintenance
* security review
* resource constraint
* uncertain external state
* scheduled delay
* approval reevaluation

## 19.1 Suspended Invariants

* no new Step is dispatched.
* no scheduler lease is required for normal execution.
* active external operations are terminal, safely paused, or marked uncertain.
* resumption conditions are recorded.
* Workflow remains nonterminal.

---

# 20. Recovering State

A Workflow enters `Recovering` when it must evaluate or apply a recovery strategy.

Recovery may follow:

* Execution failure
* Tool failure
* provider failure
* host restart
* worker disconnect
* timeout
* unknown external state
* corrupted artifact
* repository conflict

## 20.1 Recovery Actions

* retry Execution
* verify external state
* choose alternative Tool
* choose alternative worker
* restore workspace
* compensate side effect
* rebuild artifact
* request Human review
* suspend
* replan
* fail Workflow

## 20.2 Recovering Invariants

* recovery reason is explicit.
* failed attempt history is preserved.
* retry eligibility is evaluated.
* non-idempotent unknown operations are inspected first.
* recovery does not rewrite the approved Plan.
* material scope change triggers replanning.

---

# 21. Replanning State

A Workflow enters `Replanning` when the current Plan can no longer safely or adequately complete the Task.

Examples:

* required capability no longer available
* Plan assumption invalid
* repeated unrecoverable failure
* material Task amendment
* security policy change
* external environment change
* Human scope change

## 21.1 Replanning Invariants

* new normal Step dispatch stops.
* current Plan remains immutable.
* existing Workflow remains historical.
* a new Plan version is required.
* a replacement Workflow receives a new Workflow ID.
* the current Workflow becomes `Superseded` only after replacement policy is satisfied.

---

# 22. Cancelling State

A Workflow enters `Cancelling` when cancellation intent is propagating.

## 22.1 Cancellation Actions

* stop new Step dispatch
* cancel queued Steps
* request active Execution cancellation
* wait for active non-cancellable operations
* verify uncertain external state
* record completed side effects
* execute approved cleanup where required

## 22.2 Cancelling Invariants

* cancellation intent is durable.
* no new unrelated Step dispatch occurs.
* completed Steps remain completed.
* external side effects are not assumed undone.
* non-cancellable activity remains visible.
* cancellation does not erase history.

---

# 23. Cancelled State

A Workflow enters `Cancelled` when cancellation policy is satisfied.

## 23.1 Cancelled Invariants

* cancellation reason is recorded.
* cancellation actor or cause is recorded.
* required active operations are terminal, safely detached, or explicitly uncertain.
* Workflow cannot resume without replacement or explicit reopening policy.
* Workflow is terminal.
* Workflow is not reported as failed solely due to cancellation.

---

# 24. Failed State

A Workflow enters `Failed` when required Plan outcomes cannot be achieved under the current Workflow.

Causes may include:

* required Step terminal failure
* recovery exhaustion
* invalid Plan instantiation
* permanent blocker
* cancellation cleanup failure under policy
* required approval permanently unavailable
* irrecoverable external uncertainty
* security policy rejection

## 24.1 Failed Invariants

* failure reason exists.
* failure evidence exists.
* required failed Steps are identified.
* recovery history is preserved.
* Workflow is terminal.
* failure is distinct from cancellation.
* failure does not directly fail the Task; Task completion or failure policy decides.

---

# 25. Completed State

A Workflow enters `Completed` when all required completion conditions are satisfied.

## 25.1 Completion Conditions

* every required Step succeeded or was validly waived
* optional-Step policy is satisfied
* required artifacts exist
* required external side effects are verified
* required approval remains valid
* no required Step is pending
* no required Step has unknown external state
* Workflow completion result is accepted

## 25.2 Completed Invariants

* Workflow result exists.
* required Step outcomes are terminal.
* required evidence references exist.
* Workflow is terminal.
* no new Step may be dispatched.
* completion Event is emitted.
* Task completion remains a separate decision.

---

# 26. Superseded State

A Workflow enters `Superseded` when a replacement Plan and Workflow take over the remaining work.

## 26.1 Supersession Rules

* replacement Workflow reference exists.
* supersession reason exists.
* current Workflow stops dispatch.
* existing completed evidence remains valid where applicable.
* active operations are cancelled, completed, or classified.
* prior Workflow remains queryable.
* supersession is terminal.

---

# 27. Archived State

A terminal Workflow may enter `Archived`.

Archival:

* removes Workflow from active operational views
* preserves terminal outcome
* preserves Step history
* preserves Execution references
* preserves audit
* does not delete evidence

---

# 28. Workflow Transition Matrix

| From             | To               | Allowed           |
| ---------------- | ---------------- | ----------------- |
| Created          | Validating       | Yes               |
| Validating       | Ready            | Yes               |
| Validating       | Blocked          | Policy-controlled |
| Validating       | Failed           | Yes               |
| Ready            | Running          | Yes               |
| Ready            | Cancelling       | Yes               |
| Running          | AwaitingApproval | Yes               |
| Running          | AwaitingInput    | Yes               |
| Running          | Blocked          | Yes               |
| Running          | Suspending       | Yes               |
| Running          | Recovering       | Yes               |
| Running          | Replanning       | Yes               |
| Running          | Cancelling       | Yes               |
| Running          | Failed           | Yes               |
| Running          | Completed        | Yes               |
| AwaitingApproval | Running          | Yes               |
| AwaitingApproval | Blocked          | Yes               |
| AwaitingApproval | Replanning       | Yes               |
| AwaitingApproval | Cancelling       | Yes               |
| AwaitingInput    | Running          | Yes               |
| AwaitingInput    | Blocked          | Yes               |
| AwaitingInput    | Replanning       | Yes               |
| AwaitingInput    | Cancelling       | Yes               |
| Blocked          | Running          | Yes               |
| Blocked          | Recovering       | Yes               |
| Blocked          | Suspending       | Yes               |
| Blocked          | Replanning       | Yes               |
| Blocked          | Cancelling       | Yes               |
| Blocked          | Failed           | Yes               |
| Suspending       | Suspended        | Yes               |
| Suspending       | Failed           | Policy-controlled |
| Suspended        | Running          | Yes               |
| Suspended        | Recovering       | Yes               |
| Suspended        | Replanning       | Yes               |
| Suspended        | Cancelling       | Yes               |
| Recovering       | Running          | Yes               |
| Recovering       | Blocked          | Yes               |
| Recovering       | Replanning       | Yes               |
| Recovering       | Cancelling       | Yes               |
| Recovering       | Failed           | Yes               |
| Replanning       | Superseded       | Yes               |
| Replanning       | Blocked          | Yes               |
| Replanning       | Cancelling       | Yes               |
| Cancelling       | Cancelled        | Yes               |
| Cancelling       | Failed           | Policy-controlled |
| Completed        | Archived         | Yes               |
| Failed           | Archived         | Yes               |
| Cancelled        | Archived         | Yes               |
| Superseded       | Archived         | Yes               |

All unspecified transitions are invalid.

---

# 29. Workflow Step

A Workflow Step is an Entity inside the Workflow Aggregate.

It represents one runtime unit derived from one Plan Step.

## 29.1 Step Identity

Each Workflow Step has:

* Workflow Step ID
* Workflow ID
* Plan Step ID
* capability requirement
* dependency references
* condition
* optionality
* retry policy reference
* approval requirement
* recovery guidance
* state
* version or sequence metadata

## 29.2 Step Identity Rules

* Workflow Step ID is stable.
* Plan Step ID mapping is preserved.
* one Plan Step maps to one primary Workflow Step unless the Plan explicitly defines replication.
* Step identity does not change across Execution retries.
* replacement Workflow creates new Workflow Step IDs.

---

# 30. Workflow Step States

The baseline Workflow Step states are:

| State                  | Meaning                                                   |
| ---------------------- | --------------------------------------------------------- |
| `Pending`              | Step exists but dependencies or conditions are unresolved |
| `Evaluating`           | Conditions and dependencies are being evaluated           |
| `Ready`                | Step may be scheduled                                     |
| `AwaitingApproval`     | Step requires approval                                    |
| `AwaitingInput`        | Step requires input                                       |
| `Queued`               | Step was accepted for dispatch                            |
| `Dispatching`          | Execution creation or dispatch is in progress             |
| `Executing`            | An Execution is active                                    |
| `AwaitingVerification` | Execution result requires validation                      |
| `RetryPending`         | Another Execution is planned after retry evaluation       |
| `Recovering`           | Step-specific recovery is active                          |
| `Blocked`              | A known blocker prevents progress                         |
| `Suspended`            | Step is paused                                            |
| `Skipped`              | Step was intentionally not executed under valid policy    |
| `Succeeded`            | Step outcome was accepted                                 |
| `Failed`               | Step ended unsuccessfully                                 |
| `Cancelled`            | Step ended by cancellation                                |
| `Superseded`           | Replacement Workflow or Step took over                    |

---

# 31. Workflow Step State Categories

## 31.1 Pre-Execution

* `Pending`
* `Evaluating`
* `Ready`
* `AwaitingApproval`
* `AwaitingInput`
* `Queued`
* `Dispatching`

## 31.2 Active

* `Executing`
* `AwaitingVerification`
* `RetryPending`
* `Recovering`
* `Blocked`
* `Suspended`

## 31.3 Terminal

* `Skipped`
* `Succeeded`
* `Failed`
* `Cancelled`
* `Superseded`

---

# 32. Workflow Step Lifecycle

```text id="wf003"
Pending
   |
   v
Evaluating
   |
   +--> AwaitingApproval
   +--> AwaitingInput
   +--> Blocked
   +--> Skipped
   |
   v
Ready
   |
   v
Queued
   |
   v
Dispatching
   |
   v
Executing
   |
   +--> AwaitingVerification
   |        |
   |        +--> Succeeded
   |        +--> RetryPending
   |        +--> Recovering
   |        +--> Failed
   |
   +--> RetryPending
   |        |
   |        +--> Ready
   |        +--> Blocked
   |        +--> Failed
   |
   +--> Recovering
   |        |
   |        +--> Ready
   |        +--> Succeeded
   |        +--> Blocked
   |        +--> Failed
   |
   +--> Cancelled
   +--> Failed
```

---

# 33. Pending Step

A `Pending` Step:

* has not completed dependency evaluation
* is not dispatchable
* may wait for predecessor outcomes
* may wait for Workflow start
* may wait for condition inputs

---

# 34. Evaluating Step

An `Evaluating` Step is being checked for:

* dependency satisfaction
* condition outcome
* approval need
* input need
* capability availability
* security policy
* optionality
* skip eligibility

The evaluation result is deterministic from the available Domain inputs where practical.

---

# 35. Ready Step

A `Ready` Step:

* has satisfied required dependencies
* has passed its condition
* has valid approval where required
* has required inputs
* is authorized
* is not cancelled
* is eligible for scheduling

A `Ready` Step is not yet executing.

---

# 36. Queued Step

A `Queued` Step:

* has been selected for dispatch
* may wait for resource availability
* may wait for worker capacity
* remains cancellable
* must not have more than one active queue reservation without replication policy

---

# 37. Dispatching Step

A `Dispatching` Step is creating or assigning an Execution.

The transition must handle partial failure.

Possible outcomes:

* Execution created
* dispatch rejected
* resource unavailable
* duplicate dispatch detected
* lease lost
* cancellation requested

---

# 38. Executing Step

An `Executing` Step references one active Execution.

## 38.1 Executing Invariants

* active Execution ID exists.
* Execution belongs to the Step.
* no second active Execution exists unless explicitly permitted.
* Step remains nonterminal.
* cancellation and timeout remain owned by Execution but observed by Workflow.

---

# 39. AwaitingVerification Step

A Step enters `AwaitingVerification` when Execution produced a result that requires validation.

Examples:

* build output requires artifact check
* Git push requires remote branch verification
* screenshot requires image comparison
* generated document requires syntax check
* provider result requires schema validation

The Workflow may coordinate verification through additional Steps or Application services.

---

# 40. RetryPending Step

A Step enters `RetryPending` when another Execution may be attempted.

The state records:

* previous Execution
* failure category
* retry number
* earliest retry time
* retry policy
* changed inputs where applicable
* required Human approval where applicable

---

# 41. Recovering Step

A Step enters `Recovering` when recovery is more complex than a simple retry.

Examples:

* inspect external state
* repair workspace
* select alternate Tool
* switch worker
* restore artifact
* compensate partial operation
* request Human review

---

# 42. Blocked Step

A Step enters `Blocked` when a known blocker prevents execution or completion.

A blocked Step may block dependent Steps.

The Workflow may remain `Running` if other independent Steps can proceed.

---

# 43. Suspended Step

A Step enters `Suspended` during Workflow suspension or targeted pause.

A suspended Step:

* does not dispatch
* preserves state
* may resume after reevaluation
* may require approval refresh

---

# 44. Skipped Step

A Step enters `Skipped` when policy determines execution is unnecessary or not applicable.

Valid reasons include:

* condition evaluated false
* optional Step not required
* equivalent evidence already exists
* Human-approved waiver
* replacement Step satisfied the requirement

## 44.1 Skipped Invariants

* skip reason exists.
* skip policy exists.
* required Step cannot be skipped without valid waiver or condition.
* skipped Step is terminal.
* skip is distinct from cancellation.

---

# 45. Succeeded Step

A Step enters `Succeeded` when its result is accepted.

## 45.1 Success Evidence

May include:

* Execution result
* artifact reference
* external-state verification
* approval reference
* validation result
* Human acceptance

## 45.2 Success Invariants

* accepted result exists.
* required validation passed.
* required artifacts exist.
* required external state is confirmed.
* Step is terminal.
* dependent Steps may be reevaluated.

---

# 46. Failed Step

A Step enters `Failed` when no further permitted retry or recovery remains.

## 46.1 Failed Invariants

* failure reason exists.
* failure category exists.
* Execution history is referenced.
* retry policy was evaluated.
* required vs optional status is preserved.
* Step is terminal.

---

# 47. Cancelled Step

A Step enters `Cancelled` when cancellation is complete.

Cancellation may occur before or during Execution.

A cancelled Step does not satisfy success dependencies unless a specific policy allows cancellation as an acceptable terminal condition.

---

# 48. Superseded Step

A Step enters `Superseded` when another Workflow or replacement structure owns the remaining work.

Completed evidence may remain reusable if the new Plan accepts it.

---

# 49. Step Transition Matrix

| From                 | To                   | Allowed             |
| -------------------- | -------------------- | ------------------- |
| Pending              | Evaluating           | Yes                 |
| Pending              | Cancelled            | Yes                 |
| Pending              | Superseded           | Yes                 |
| Evaluating           | Ready                | Yes                 |
| Evaluating           | AwaitingApproval     | Yes                 |
| Evaluating           | AwaitingInput        | Yes                 |
| Evaluating           | Blocked              | Yes                 |
| Evaluating           | Skipped              | Yes                 |
| Evaluating           | Failed               | Yes                 |
| Ready                | Queued               | Yes                 |
| Ready                | AwaitingApproval     | Yes                 |
| Ready                | Blocked              | Yes                 |
| Ready                | Suspended            | Yes                 |
| Ready                | Cancelled            | Yes                 |
| Queued               | Dispatching          | Yes                 |
| Queued               | Ready                | Policy-controlled   |
| Queued               | Suspended            | Yes                 |
| Queued               | Cancelled            | Yes                 |
| Dispatching          | Executing            | Yes                 |
| Dispatching          | Ready                | Recovery-controlled |
| Dispatching          | Blocked              | Yes                 |
| Dispatching          | Failed               | Yes                 |
| Dispatching          | Cancelled            | Yes                 |
| Executing            | AwaitingVerification | Yes                 |
| Executing            | RetryPending         | Yes                 |
| Executing            | Recovering           | Yes                 |
| Executing            | Succeeded            | Yes                 |
| Executing            | Failed               | Yes                 |
| Executing            | Cancelled            | Yes                 |
| AwaitingVerification | Succeeded            | Yes                 |
| AwaitingVerification | RetryPending         | Yes                 |
| AwaitingVerification | Recovering           | Yes                 |
| AwaitingVerification | Failed               | Yes                 |
| AwaitingVerification | Cancelled            | Yes                 |
| RetryPending         | Ready                | Yes                 |
| RetryPending         | Blocked              | Yes                 |
| RetryPending         | Failed               | Yes                 |
| RetryPending         | Cancelled            | Yes                 |
| Recovering           | Ready                | Yes                 |
| Recovering           | Succeeded            | Yes                 |
| Recovering           | Blocked              | Yes                 |
| Recovering           | Failed               | Yes                 |
| Recovering           | Cancelled            | Yes                 |
| Blocked              | Evaluating           | Yes                 |
| Blocked              | Recovering           | Yes                 |
| Blocked              | Suspended            | Yes                 |
| Blocked              | Failed               | Yes                 |
| Blocked              | Cancelled            | Yes                 |
| Suspended            | Evaluating           | Yes                 |
| Suspended            | Ready                | Policy-controlled   |
| Suspended            | Recovering           | Yes                 |
| Suspended            | Cancelled            | Yes                 |

All unspecified transitions are invalid.

---

# 50. Plan-to-Workflow Transformation

A Workflow is created from one Execution Plan version.

## 50.1 Transformation Inputs

* Task ID
* Plan ID
* Plan version
* Plan state
* Plan Steps
* dependencies
* conditions
* approval requirements
* capability requirements
* retry guidance
* recovery guidance
* optionality
* acceptance criteria

## 50.2 Transformation Outputs

* Workflow ID
* Workflow Steps
* Step dependency graph
* approval gates
* input gates
* scheduling metadata
* initial Workflow state
* Plan mapping records

## 50.3 Transformation Rules

* only an eligible Plan may instantiate a Workflow.
* approved Plan is not mutated.
* every Plan Step maps to a Workflow Step.
* Plan dependency identities are preserved.
* capability references remain provider-neutral.
* invalid Plan graph rejects Workflow creation.
* transformation is deterministic for the same Plan version and policy version where practical.

---

# 51. Workflow Step Mapping

Each mapping record includes:

* Plan Step ID
* Workflow Step ID
* capability
* optionality
* approval requirement
* dependency list
* condition
* retry policy reference
* recovery policy reference

The mapping is immutable after Workflow validation.

---

# 52. Dependency Model

A Step dependency expresses a prerequisite relationship.

## 52.1 Dependency Types

* `Success`
* `Terminal`
* `Completion`
* `ArtifactAvailable`
* `ApprovalGranted`
* `ConditionSatisfied`
* `AnySucceeded`
* `AllSucceeded`
* `Failure`
* `HumanDecision`

## 52.2 Success Dependency

The predecessor must be `Succeeded`.

## 52.3 Terminal Dependency

The predecessor may be any allowed terminal state.

## 52.4 Artifact Dependency

A required artifact must exist and pass validation.

## 52.5 Failure Dependency

A recovery Step may depend on another Step failing.

---

# 53. Dependency Invariants

1. Step cannot depend on itself.
2. required dependency graph is acyclic.
3. dependency target exists.
4. dependency type is explicit.
5. dependency evaluation is deterministic.
6. failed required predecessor blocks dependent success-path Step.
7. optional predecessor semantics are explicit.
8. dependency changes after validation require a replacement Workflow or approved mutation policy.
9. dependency history is preserved.
10. cross-Workflow dependency requires explicit external reference policy.

---

# 54. Dependency Graph Validation

Validation checks:

* missing Step IDs
* self-reference
* cycles
* incompatible dependency types
* impossible conditions
* unreachable required Steps
* multiple contradictory approval gates
* terminal Step with outgoing impossible dependency
* optional-Step ambiguity

---

# 55. Step Readiness

A Step is ready when all applicable rules pass.

## 55.1 Readiness Inputs

* Step state
* Workflow state
* dependency states
* condition result
* approval validity
* required input
* capability availability
* authorization
* resource policy
* cancellation state
* retry timing

## 55.2 Readiness Decision

A readiness decision may be:

* Ready
* PendingDependency
* AwaitingApproval
* AwaitingInput
* Blocked
* Skipped
* Cancelled
* Invalid

The decision includes reasons.

---

# 56. Step Condition

A Step Condition determines whether a Step applies.

Examples:

* run tests only if source changed
* capture screenshot only if PowerPoint opened
* push only if commit exists
* perform recovery only if verification failed
* run Frontier reasoning only if escalation approved

## 56.1 Condition Rules

* condition is defined before Workflow validation.
* condition input sources are explicit.
* condition evaluation is deterministic where practical.
* condition cannot execute a Tool directly.
* false condition may produce `Skipped`.
* invalid condition blocks or fails validation.
* condition result is preserved.

---

# 57. Optional Steps

A Step may be optional.

Optionality affects Workflow completion.

## 57.1 Optional-Step Rules

* optionality is explicit.
* optional failure does not automatically fail Workflow.
* optional Step may still require approval.
* optional Step success evidence remains usable.
* skipped optional Step must have a reason.
* dependencies on optional Steps define acceptable terminal outcomes.
* a Step cannot become optional after approval without Plan change.

---

# 58. Required Steps

A required Step must satisfy its acceptance condition for Workflow completion unless validly waived.

Required Step terminal outcomes:

* `Succeeded`
* `Skipped` only with valid waiver or false condition
* `Failed` causes recovery, replanning, or Workflow failure
* `Cancelled` prevents normal completion
* `Superseded` requires replacement evidence

---

# 59. Parallel Steps

Steps may execute in parallel when:

* dependencies permit
* resource policy permits
* repository workspace policy permits
* Tool concurrency permits
* approval permits
* side effects do not conflict

## 59.1 Parallelism Rules

* parallelism is not inferred solely from sequence numbers.
* shared repository writes require serialization or isolated workspaces.
* shared desktop application automation may require serialization.
* Local AI concurrency may be bounded.
* artifact writes avoid path collision.
* failure of one parallel Step does not automatically cancel unrelated Steps unless policy requires.

---

# 60. Sequential Steps

Sequential ordering may be required by:

* dependency
* shared resource
* side effect
* verification
* approval
* Human review
* Tool limitation

Sequence is represented through dependencies rather than hidden scheduler behavior.

---

# 61. Fan-Out and Fan-In

## 61.1 Fan-Out

One predecessor enables multiple parallel Steps.

```text id="wf004"
       Step A
      /      \
     v        v
 Step B    Step C
```

## 61.2 Fan-In

Multiple Steps must complete before another Step begins.

```text id="wf005"
 Step B    Step C
      \      /
       v    v
       Step D
```

Fan-in policy defines whether:

* all predecessors must succeed
* any predecessor may succeed
* all must become terminal
* selected artifacts must exist

---

# 62. Scheduler Boundary

The scheduler is an Application or Infrastructure concern.

The Workflow Domain determines eligibility.

The scheduler determines when eligible work receives capacity.

## 62.1 Domain Responsibilities

* Step readiness
* priority inputs
* dependency validity
* cancellation state
* authorization requirements
* dispatch eligibility

## 62.2 Scheduler Responsibilities

* queue order
* worker capacity
* lease acquisition
* resource allocation
* fairness
* dispatch timing

The scheduler cannot dispatch a Domain-ineligible Step.

---

# 63. Dispatch Eligibility

A Step is dispatchable only when:

* Workflow state permits dispatch
* Step state is `Ready`
* authorization passes
* approval is valid
* capability is available
* resource policy permits
* no cancellation intent applies
* scheduler lease is valid
* repository or exclusive resource lock is available where required

---

# 64. Dispatch Record

A dispatch record may include:

* Dispatch ID
* Workflow ID
* Workflow Step ID
* scheduler instance
* lease ID
* attempt number
* selected execution host class
* dispatch timestamp
* expiration
* result

A dispatch record is not the Execution itself.

---

# 65. Execution Creation

The Application layer coordinates creation of an Execution for a Step.

Typical flow:

```text id="wf006"
Workflow Step Ready
    |
    v
Dispatch Authorized
    |
    v
Create Execution Command
    |
    v
Execution Created
    |
    v
Workflow Step Executing
```

The Workflow stores the Execution reference.

The Execution Aggregate owns execution lifecycle.

---

# 66. Active Execution Reference

A Workflow Step may record:

* current Execution ID
* previous Execution IDs
* start timestamp
* dispatch identity
* expected capability
* execution status observation

The Workflow does not modify Execution state directly.

---

# 67. Execution Result Handling

When an Execution reaches a terminal or significant state, the Workflow Engine evaluates the result.

Possible decisions:

* accept Step success
* request verification
* schedule retry
* enter recovery
* block Step
* fail Step
* cancel Step
* replan

---

# 68. Result Acceptance

A result is accepted only when:

* Execution belongs to the Step
* result version is current
* capability matches
* required artifacts exist
* required validation passes
* required external state is confirmed
* no cancellation policy invalidates acceptance
* result classification is acceptable

Late or duplicate results are handled idempotently.

---

# 69. Late Result

A late result may arrive after:

* cancellation
* timeout
* recovery
* replacement Execution
* Workflow supersession
* Host restart

## 69.1 Late-Result Rules

* result is preserved.
* result does not overwrite newer accepted state.
* external side effects are still evaluated.
* duplicate terminal outcome is ignored or reconciled.
* Human review may be required.
* audit and correlation are preserved.

---

# 70. Retry Coordination

Retry is coordinated by Workflow and Execution policies.

The Workflow determines whether another Execution may be created for the Step.

## 70.1 Retry Inputs

* Step optionality
* failure category
* Execution retry eligibility
* idempotency
* attempt count
* retry limit
* retry delay
* external-state certainty
* available Tool alternatives
* cancellation
* approval validity
* Task constraints

## 70.2 Retry Outcomes

* Retry
* Recover
* Block
* Fail
* Replan
* AwaitApproval
* HumanReview

---

# 71. Retry Invariants

1. Retry creates a new Execution or Execution Attempt according to the Execution Model.
2. previous failure remains immutable.
3. retry count is monotonic.
4. retry policy is explicit.
5. non-idempotent unknown external state is inspected first.
6. cancellation prevents new retry.
7. expired approval is reevaluated.
8. changed capability or scope may require replanning.
9. retry exhaustion is explicit.
10. retry scheduling is durable.

---

# 72. Retry Delay

A retry may be immediate or delayed.

Delay inputs:

* failure category
* rate limit
* resource pressure
* provider health
* Tool health
* policy
* Human instruction

The Workflow stores the earliest eligible retry time.

A deterministic clock is used in Domain tests.

---

# 73. Recovery Coordination

Recovery is used when normal retry is insufficient.

## 73.1 Recovery Types

* state verification
* workspace repair
* artifact reconstruction
* alternative Tool selection
* alternative worker selection
* environment reset
* compensation
* Human review
* approval renewal
* replanning

## 73.2 Recovery Record

A recovery record includes:

* Recovery ID
* Workflow ID
* Step ID
* trigger
* failed Execution reference
* selected strategy
* rationale
* approval requirement
* state
* result
* timestamps

---

# 74. External-State Verification

Recovery may require verification of:

* Git commit
* remote branch
* saved file
* PowerPoint document
* build process
* artifact
* external provider request
* remote Tool Worker operation

Verification outcome:

* ConfirmedSucceeded
* ConfirmedFailed
* NotStarted
* StillRunning
* Inconsistent
* Unknown

`Unknown` does not permit normal success completion.

---

# 75. Compensation

Compensation is a separate approved action intended to reduce or reverse a prior side effect.

Examples:

* delete temporary branch
* restore file backup
* close application
* remove temporary artifact
* revert generated change

## 75.1 Compensation Rules

* compensation is not automatic rollback.
* compensation has its own capability and Execution.
* compensation may fail.
* original side effect remains in history.
* destructive compensation may require approval.
* compensation does not erase audit evidence.

---

# 76. Replanning

Replanning is required when the current Plan is no longer valid.

## 76.1 Replanning Triggers

* Plan assumption invalid
* Task materially changed
* required capability absent
* repeated recovery failure
* new security constraint
* changed repository state
* changed external application state
* Human direction change

## 76.2 Replanning Flow

```text id="wf007"
Workflow Recovering
    |
    v
Current Plan Insufficient
    |
    v
Workflow Replanning
    |
    v
New Plan Version
    |
    v
New Approval
    |
    v
Replacement Workflow
    |
    v
Old Workflow Superseded
```

---

# 77. Approval Gates

A Workflow Step may require an Approval Gate.

## 77.1 Approval Gate Fields

* Gate ID
* approval type
* target Step
* scope
* risk
* provider
* repository
* branch
* affected files
* expiration
* Approval ID
* state

## 77.2 Approval Gate States

* NotRequested
* Requested
* Approved
* Rejected
* Revoked
* Expired
* Invalid

## 77.3 Approval Gate Rules

* gated Step cannot dispatch without valid approval.
* approval scope must match Step scope.
* material scope change invalidates approval.
* rejection is not Tool failure.
* expired approval may be requested again.
* Approval Aggregate remains authoritative.

---

# 78. Human Input Gates

A Step may require Human input that is not an approval.

Examples:

* choose branch
* provide missing path
* select conflict resolution
* confirm baseline
* identify target slide

Human input is validated before it changes readiness.

Human input does not automatically grant approval.

---

# 79. Workflow Cancellation

Cancellation may originate from:

* Task cancellation
* Human request
* security policy
* Host shutdown policy
* supersession
* administrative action

## 79.1 Cancellation Propagation

The Workflow Engine:

* marks cancellation intent
* stops new dispatch
* cancels queued Steps
* requests active Execution cancellation
* tracks completion
* verifies uncertain operations
* determines final Workflow cancellation

## 79.2 Partial Completion

Completed Steps remain completed.

Artifacts and external side effects remain recorded.

Cancellation does not imply rollback.

---

# 80. Workflow Suspension

Suspension differs from cancellation.

Suspension means:

* work may resume
* state is preserved
* no terminal outcome is declared
* approvals may expire during pause
* external state may require reevaluation

---

# 81. Workflow Resumption

Resumption requires:

* Workflow state is `Suspended`
* actor or policy authorized
* blockers reevaluated
* approval validity reevaluated
* resource and capability availability reevaluated
* active external state inspected
* expected version matches

Resumption returns the Workflow to `Running` or `Recovering`.

---

# 82. Workflow Failure

Workflow failure is a Domain decision based on required Step outcomes.

The Workflow does not fail merely because:

* one optional Step failed
* one Tool became temporarily unavailable
* approval was rejected
* Human input is delayed
* the Host restarted
* one attempt timed out

Failure occurs when current policy determines the Workflow cannot satisfy the Plan.

---

# 83. Workflow Completion

Workflow completion is evaluated through a Workflow Completion Policy.

## 83.1 Completion Inputs

* required Step states
* optional Step policy
* required artifacts
* verification records
* approval validity
* unresolved blockers
* unresolved unknown state
* Plan acceptance criteria
* Workflow result

## 83.2 Completion Decisions

* Complete
* Incomplete
* AwaitingVerification
* AwaitingApproval
* Blocked
* Recover
* Replan
* Fail

---

# 84. Workflow Result

A Workflow Result may include:

* Workflow ID
* Task ID
* Plan ID and version
* result state
* completed Step references
* skipped Step references
* failed optional Step references
* artifact references
* external references
* verification summary
* completion timestamp
* remaining warnings

The result does not embed large artifact content.

---

# 85. Workflow Replacement

A replacement Workflow may reuse accepted evidence from the prior Workflow.

## 85.1 Evidence Reuse Rules

Evidence may be reused only when:

* source remains valid
* source version is known
* new Plan accepts it
* classification is compatible
* external state remains valid
* approval scope remains valid where applicable

## 85.2 Replacement Rules

* new Workflow ID
* new Plan version
* explicit predecessor reference
* reused evidence list
* invalidated evidence list
* old Workflow becomes `Superseded`

---

# 86. Workflow Commands

Baseline Workflow commands include:

* CreateWorkflow
* ValidateWorkflow
* MarkWorkflowReady
* StartWorkflow
* EvaluateWorkflow
* EvaluateStep
* MarkStepReady
* QueueStep
* DispatchStep
* AttachExecution
* RecordExecutionResult
* MarkStepAwaitingVerification
* AcceptStepResult
* ScheduleStepRetry
* StartStepRecovery
* MarkStepBlocked
* UnblockStep
* RequestWorkflowApproval
* RecordWorkflowApprovalObservation
* RequestWorkflowInput
* RecordWorkflowInput
* SuspendWorkflow
* ResumeWorkflow
* StartWorkflowRecovery
* StartWorkflowReplanning
* RequestWorkflowCancellation
* CompleteWorkflowCancellation
* FailWorkflow
* CompleteWorkflow
* SupersedeWorkflow
* ArchiveWorkflow

---

# 87. CreateWorkflow Command

## 87.1 Inputs

* Task ID
* Plan ID
* Plan version
* actor or system identity
* correlation
* expected Plan approval reference
* idempotency key

## 87.2 Preconditions

* Task exists and is eligible.
* Plan exists.
* Plan version is fixed.
* Plan is eligible for instantiation.
* actor is authorized.
* duplicate Workflow policy passes.

## 87.3 Result

* Workflow created in `Created`
* Workflow Steps instantiated
* WorkflowCreated Event
* version assigned

---

# 88. ValidateWorkflow Command

## 88.1 Preconditions

* Workflow is `Created` or validation-retry eligible
* expected version matches

## 88.2 Validation

* Plan mapping
* graph
* capability requirements
* approval gates
* conditions
* optionality
* project compatibility
* security policy

## 88.3 Result

* `Ready`
* `Blocked`
* `Failed`

---

# 89. StartWorkflow Command

## 89.1 Preconditions

* Workflow is `Ready`
* actor or scheduler authorized
* expected version matches
* cancellation not requested
* required approval valid

## 89.2 Result

* Workflow becomes `Running`
* initial Steps evaluated
* WorkflowStarted Event

---

# 90. EvaluateStep Command

## 90.1 Inputs

* Workflow Step ID
* dependency snapshot
* approval observation
* input observation
* capability observation
* expected Workflow version

## 90.2 Result

* Step becomes `Ready`
* `AwaitingApproval`
* `AwaitingInput`
* `Blocked`
* `Skipped`
* remains `Pending`

---

# 91. QueueStep Command

## 91.1 Preconditions

* Workflow is dispatch-capable
* Step is `Ready`
* authorization passes
* scheduler lease valid
* expected version matches

## 91.2 Result

* Step becomes `Queued`
* StepQueued Event

---

# 92. DispatchStep Command

## 92.1 Preconditions

* Step is `Queued`
* dispatch record valid
* cancellation not requested
* capability still available
* resource reservation valid

## 92.2 Result

* Step becomes `Dispatching`
* Application service creates Execution
* Execution reference attached
* Step becomes `Executing`

Partial failure is handled explicitly.

---

# 93. RecordExecutionResult Command

## 93.1 Inputs

* Execution ID
* terminal or significant result
* result version
* evidence
* expected Workflow version

## 93.2 Validation

* Execution belongs to Step
* result is not stale
* duplicate result handled
* Step state allows observation

## 93.3 Result

* Step success
* verification
* retry
* recovery
* block
* failure
* cancellation

---

# 94. AcceptStepResult Command

## 94.1 Preconditions

* Step is `Executing` or `AwaitingVerification`
* accepted result exists
* validation passed
* required artifacts exist
* external state verified where required

## 94.2 Result

* Step becomes `Succeeded`
* StepSucceeded Event
* dependents reevaluated
* Workflow completion reevaluated

---

# 95. ScheduleStepRetry Command

## 95.1 Preconditions

* Step retry policy permits
* cancellation not requested
* attempts remain
* external state is safe
* expected version matches

## 95.2 Result

* Step becomes `RetryPending`
* retry timing stored
* StepRetryScheduled Event

---

# 96. StartStepRecovery Command

## 96.1 Preconditions

* failure requires recovery
* recovery strategy exists
* required approval exists
* expected version matches

## 96.2 Result

* Step becomes `Recovering`
* Workflow may become `Recovering`
* RecoveryStarted Event

---

# 97. SuspendWorkflow Command

## 97.1 Preconditions

* Workflow is suspendable
* actor authorized
* reason exists
* expected version matches

## 97.2 Result

* Workflow becomes `Suspending`
* new dispatch stops
* active operations coordinated
* Workflow becomes `Suspended` when safe

---

# 98. ResumeWorkflow Command

## 98.1 Preconditions

* Workflow is `Suspended`
* actor authorized
* blockers and approvals reevaluated
* expected version matches

## 98.2 Result

* Workflow becomes `Running` or `Recovering`
* suspended Steps reevaluated
* WorkflowResumed Event

---

# 99. RequestWorkflowCancellation Command

## 99.1 Preconditions

* Workflow is nonterminal
* actor authorized
* expected version matches

## 99.2 Result

* Workflow becomes `Cancelling`
* cancellation intent stored
* queued and pending Steps cancelled
* active Executions receive cancellation request

---

# 100. CompleteWorkflow Command

## 100.1 Preconditions

* completion policy returns Complete
* required Step evidence exists
* no unresolved required unknown state
* expected version matches

## 100.2 Result

* Workflow becomes `Completed`
* Workflow Result stored
* WorkflowCompleted Event

---

# 101. FailWorkflow Command

## 101.1 Preconditions

* failure policy returns terminal failure
* evidence exists
* expected version matches

## 101.2 Result

* Workflow becomes `Failed`
* failure result stored
* WorkflowFailed Event

---

# 102. SupersedeWorkflow Command

## 102.1 Preconditions

* replacement Workflow exists or is being atomically linked
* current Workflow is replanning or replacement-eligible
* active operations classified
* expected version matches

## 102.2 Result

* Workflow becomes `Superseded`
* replacement reference stored
* remaining Steps superseded or cancelled
* WorkflowSuperseded Event

---

# 103. Workflow Queries

Baseline queries include:

* GetWorkflow
* GetWorkflowState
* GetWorkflowHistory
* GetWorkflowSteps
* GetReadySteps
* GetQueuedSteps
* GetExecutingSteps
* GetBlockedSteps
* GetStepsAwaitingApproval
* GetStepsAwaitingInput
* GetRetryPendingSteps
* GetRecoveringSteps
* GetWorkflowResult
* GetWorkflowProgress
* GetWorkflowDependencies
* GetWorkflowExecutionReferences
* GetRecoverableWorkflows
* GetSuspendedWorkflows
* GetWorkflowsByTask
* GetReplacementWorkflow

---

# 104. Workflow Read Models

Possible read models:

* Workflow Summary
* Workflow Detail
* Workflow Timeline
* Step List
* Dependency Graph
* Active Execution View
* Approval Gate View
* Recovery View
* Failure Summary
* Completion Evidence View
* Workflow Comparison View

Read models may be eventually consistent.

---

# 105. Workflow Progress

Workflow progress is derived.

Possible inputs:

* required Step count
* succeeded Step count
* skipped Step count
* optional Step count
* active Step count
* blocked Step count
* verification status

## 105.1 Progress Rules

* progress is not authoritative completion.
* optional Steps are weighted according to policy.
* parallel execution does not imply linear time.
* failed Step may reduce confidence but not necessarily percentage.
* unknown state is visible.
* `100%` does not replace completion policy.

---

# 106. Workflow Domain Events

Baseline Workflow Events include:

* WorkflowCreated
* WorkflowValidationStarted
* WorkflowValidated
* WorkflowValidationFailed
* WorkflowMarkedReady
* WorkflowStarted
* WorkflowAwaitingApproval
* WorkflowAwaitingInput
* WorkflowBlocked
* WorkflowUnblocked
* WorkflowSuspensionRequested
* WorkflowSuspended
* WorkflowResumed
* WorkflowRecoveryStarted
* WorkflowRecoveryCompleted
* WorkflowReplanningStarted
* WorkflowCancellationRequested
* WorkflowCancelled
* WorkflowFailed
* WorkflowCompleted
* WorkflowSuperseded
* WorkflowArchived
* WorkflowStepCreated
* WorkflowStepEvaluated
* WorkflowStepReady
* WorkflowStepAwaitingApproval
* WorkflowStepAwaitingInput
* WorkflowStepQueued
* WorkflowStepDispatching
* WorkflowStepExecutionAttached
* WorkflowStepAwaitingVerification
* WorkflowStepRetryScheduled
* WorkflowStepRecoveryStarted
* WorkflowStepBlocked
* WorkflowStepSkipped
* WorkflowStepSucceeded
* WorkflowStepFailed
* WorkflowStepCancelled
* WorkflowStepSuperseded

---

# 107. Workflow Event Envelope

Each Workflow Event includes:

* Event ID
* Event type
* Event version
* Workflow ID
* Workflow version
* Task ID
* Plan ID
* Plan version
* Workflow Step ID where applicable
* occurred timestamp
* actor or system identity
* correlation ID
* causation ID
* classification
* payload

Secret values are prohibited.

---

# 108. WorkflowCreated Event

May include:

* Workflow ID
* Task ID
* Plan ID
* Plan version
* Step count
* initial state
* creation timestamp

It does not include full Plan content.

---

# 109. WorkflowStepReady Event

May include:

* Workflow ID
* Workflow Step ID
* capability
* priority inputs
* readiness timestamp
* dependency summary
* required approval status

It does not assign a concrete Tool.

---

# 110. WorkflowCompleted Event

May include:

* Workflow ID
* Task ID
* Plan ID and version
* result summary
* completed Step count
* skipped Step count
* optional failure count
* artifact references
* completion timestamp

---

# 111. WorkflowFailed Event

May include:

* Workflow ID
* failed required Steps
* failure category
* recovery summary
* evidence references
* failure timestamp

Sensitive diagnostics are referenced rather than embedded where practical.

---

# 112. Correlation and Causation

A Workflow preserves correlation from the Task.

Typical causal chain:

```text id="wf008"
StartWorkflow Command
    |
    v
WorkflowStarted Event
    |
    v
EvaluateStep Command
    |
    v
WorkflowStepReady Event
    |
    v
DispatchStep Command
    |
    v
ExecutionCreated Event
```

Correlation does not grant permission.

---

# 113. Workflow Version

The Workflow uses optimistic concurrency.

The version increments for authoritative mutations including:

* Workflow state transition
* Step state transition
* Execution reference attachment
* blocker change
* approval observation
* input gate change
* retry schedule
* recovery decision
* cancellation intent
* result completion

---

# 114. Concurrency Scenarios

Concurrency risks include:

* two schedulers queue the same Step
* cancellation during dispatch
* result arrival during retry scheduling
* late success after timeout
* approval revocation during dispatch
* recovery and normal result arriving together
* replacement Workflow creation during active execution
* duplicate Event delivery
* two Host instances claiming Workflow ownership

---

# 115. Concurrency Controls

Controls include:

* expected Workflow version
* Step state guard
* idempotency key
* dispatch lease
* Workflow ownership lease
* unique active Execution constraint
* duplicate result detection
* outbox
* inbox or consumer deduplication
* repository lock
* resource reservation

---

# 116. Workflow Ownership Lease

A distributed or multi-instance scheduler may use a Workflow ownership lease.

The lease includes:

* Workflow ID
* owner instance
* lease ID
* acquired time
* expiration
* renewal time
* version

## 116.1 Lease Rules

* only current owner may dispatch.
* lease expiration does not imply active external work stopped.
* new owner performs recovery inspection.
* lease loss stops new dispatch.
* Domain state remains authoritative.

---

# 117. Step Dispatch Lease

A Step dispatch lease prevents duplicate dispatch.

It does not replace Workflow state.

The lease is valid only for:

* one Step
* one dispatch attempt
* one scheduler owner
* one bounded time

---

# 118. Idempotency

Idempotency applies to commands such as:

* CreateWorkflow
* StartWorkflow
* EvaluateStep
* QueueStep
* AttachExecution
* RecordExecutionResult
* RequestWorkflowCancellation
* CompleteWorkflow

A duplicate compatible command returns the existing result.

A conflicting duplicate is rejected.

---

# 119. Duplicate Execution Result

Duplicate results may occur through Event redelivery.

Rules:

* identical terminal result is ignored or acknowledged.
* conflicting terminal result triggers reconciliation.
* stale result does not overwrite accepted state.
* external references are preserved.
* audit may record inconsistency.

---

# 120. Transaction Boundary

A Workflow mutation transaction should normally include:

* Workflow state update
* Step state update where applicable
* version update
* transition record
* outbox Event

Example:

```text id="wf009"
Step: Ready -> Queued
+
Workflow Version Increment
+
Step Transition Record
+
WorkflowStepQueued Outbox Event
```

Execution creation is coordinated across Aggregate boundaries.

---

# 121. Workflow Persistence

Workflow persistence must preserve:

* Workflow identity
* Task and Plan references
* current state
* Step states
* dependency graph
* active Execution references
* retry schedule
* blocker records
* approval references
* input gates
* recovery history
* cancellation intent
* result
* version
* transition history

---

# 122. Workflow Repository Port

The Application Layer may depend on a Workflow Repository port supporting logical operations such as:

* load Workflow
* save Workflow
* check version
* append transition
* search ready Workflows
* search recoverable Workflows
* search retry-due Steps
* acquire ownership lease
* release ownership lease
* store outbox Event atomically

Exact contracts belong to later Specifications.

---

# 123. Workflow Recovery After Restart

After Host restart, the Workflow Engine inspects Workflows in active states.

## 123.1 Recovery Inputs

* Workflow state
* Step states
* active Execution references
* dispatch leases
* retry schedules
* approval validity
* cancellation intent
* external operation references
* last transition
* Host shutdown record

## 123.2 Recovery Outcomes

* resume Running
* remain Suspended
* enter Recovering
* enter Blocked
* continue Cancelling
* fail
* request Human review

---

# 124. Recovery by Step State

## 124.1 Queued

Determine whether dispatch occurred.

## 124.2 Dispatching

Inspect whether Execution was created.

## 124.3 Executing

Load Execution state and inspect external operation if necessary.

## 124.4 AwaitingVerification

Resume verification.

## 124.5 RetryPending

Reevaluate retry timing and policy.

## 124.6 Recovering

Resume or restart recovery idempotently.

---

# 125. Unknown Dispatch State

If the Host failed after sending a dispatch request but before storing the Execution reference:

* inspect dispatch idempotency key
* query Execution store
* query worker where applicable
* attach existing Execution if found
* create new Execution only when safe
* otherwise enter recovery or Human review

---

# 126. Host Shutdown

During graceful shutdown:

* stop new Workflow starts
* stop new Step dispatch
* preserve queued state
* request safe suspension where configured
* persist Workflow state
* release leases
* flush outbox
* do not mark Workflow failed solely because of shutdown

---

# 127. Workflow and Task

A Workflow belongs to one Task.

The Workflow:

* does not modify Task state directly
* emits outcome Events
* exposes Workflow result
* allows Task completion policy to evaluate the result

A Task may have multiple Workflows.

---

# 128. Workflow and Plan

A Workflow belongs to one Plan version.

The Workflow:

* does not modify the Plan
* preserves Plan Step mapping
* preserves approval reference
* may become superseded when replanning occurs

---

# 129. Workflow and Approval

The Workflow stores approval references and observations.

The Approval Aggregate owns:

* approval request
* decision
* expiration
* revocation

The Workflow reevaluates approval validity before gated dispatch.

---

# 130. Workflow and Execution

The Workflow creates or requests Executions through Application coordination.

The Workflow owns:

* whether a Step may execute
* which Execution belongs to the Step
* whether the Step accepts the result

The Execution owns:

* Attempt lifecycle
* timeout
* cancellation
* Tool Invocation coordination
* result formation

---

# 131. Workflow and Tool

The Workflow references capabilities.

It does not:

* select a Tool class directly
* call the Tool
* store provider SDK data
* manage Tool health
* grant Tool permission

Tool resolution occurs through the Tool Host.

---

# 132. Workflow and Artifact

Workflow Steps may require or produce artifacts.

The Workflow stores Artifact IDs and acceptance observations.

The Artifact Aggregate owns:

* content hash
* location
* classification
* retention
* integrity state

---

# 133. Workflow and Events

Events notify other components of Workflow facts.

Events do not:

* dispatch Steps by themselves
* grant approval
* change Workflow ownership
* guarantee subscriber success
* replace commands

Subscribers may issue authorized commands.

---

# 134. Workflow and Memory

Workflow-scoped Memory may preserve:

* recent Step decisions
* recovery notes
* current blockers
* temporary summaries
* active execution context

Memory does not become authoritative Workflow state.

---

# 135. Workflow and Knowledge

Workflow outcomes may create Knowledge Candidates.

Examples:

* successful recovery procedure
* repeated Tool failure pattern
* validated environment constraint
* effective Workflow template

Knowledge capture remains governed by the Knowledge Manager.

---

# 136. Workflow Security

Security controls include:

* Task and project scope
* Plan approval binding
* Step capability authorization
* protected branch gates
* Frontier disclosure gates
* Tool trust
* remote worker authorization
* immutable transition history
* audit
* classification propagation

---

# 137. Workflow Authorization

Authorization may be required for:

* Workflow start
* privileged Step dispatch
* protected branch Step
* external disclosure Step
* destructive recovery
* compensation
* suspension
* resumption
* cancellation
* supersession
* archival

---

# 138. Workflow Audit

Audit-worthy actions include:

* Workflow start
* approval-gated dispatch
* protected branch operation
* Frontier disclosure
* destructive recovery
* compensation
* cancellation
* supersession
* administrative suspension
* manual Step override
* completion override
* optional required-Step waiver

---

# 139. Workflow Privacy

Workflow records should avoid embedding:

* full source code
* full prompts
* secret values
* screenshots
* large Tool output
* provider credentials

Such content is referenced through classified artifacts or Context Packages.

---

# 140. Workflow Retention

Retention includes:

* Workflow state
* Step states
* transition history
* Execution references
* approval references
* recovery decisions
* result
* artifact references

Exact retention duration belongs to policy.

---

# 141. Workflow Deletion

Hard deletion is exceptional.

Preferred alternatives:

* archival
* tombstone
* restricted access
* anonymization

Deletion must preserve required Task traceability and audit.

---

# 142. Workflow Validation Service

A Workflow Validation Service may evaluate:

* Plan eligibility
* graph validity
* Step mapping
* approval requirements
* condition validity
* capability semantics
* optionality
* policy compliance

It does not perform Tool or network I/O directly.

---

# 143. Step Readiness Policy

A Step Readiness Policy evaluates:

* dependencies
* Workflow state
* Step state
* condition
* approval
* input
* capability
* authorization
* cancellation
* retry timing

It returns a decision and rationale.

---

# 144. Workflow Completion Policy

A Workflow Completion Policy evaluates:

* required Steps
* optional Steps
* skipped Steps
* artifacts
* external verification
* approvals
* unresolved states

It returns a completion decision.

---

# 145. Workflow Failure Policy

A Workflow Failure Policy evaluates:

* required Step failures
* recovery exhaustion
* retry exhaustion
* permanent blockers
* policy rejection
* unknown external state
* cancellation cleanup failure

It preserves the distinction between failure, cancellation, and supersession.

---

# 146. Workflow Recovery Policy

A Workflow Recovery Policy may return:

* Retry
* VerifyExternalState
* UseAlternativeTool
* UseAlternativeWorker
* RepairWorkspace
* Compensate
* AwaitApproval
* AwaitInput
* Suspend
* Replan
* Fail
* HumanReview

---

# 147. Workflow Cancellation Policy

A Workflow Cancellation Policy evaluates:

* current Workflow state
* active Steps
* active Executions
* idempotency
* external side effects
* cleanup requirements
* authorization
* force rules

---

# 148. Workflow Supersession Policy

A Workflow Supersession Policy evaluates:

* replacement Plan
* replacement Workflow
* active operations
* reusable evidence
* invalidated evidence
* approval
* Task state
* cancellation requirements

---

# 149. Domain Service Boundaries

Workflow Domain Services may depend on:

* Workflow entities
* Step states
* dependency graph
* policy inputs
* approval observations
* capability observations
* abstract time

They do not depend on:

* database SDK
* Tool SDK
* AI provider
* HTTP
* operating-system process
* Event Bus implementation
* UI

---

# 150. Workflow Error Model

Workflow-specific errors may include:

* WorkflowNotFound
* WorkflowVersionConflict
* InvalidWorkflowState
* InvalidWorkflowTransition
* InvalidStepState
* InvalidStepTransition
* WorkflowPlanMismatch
* WorkflowPlanNotApproved
* WorkflowGraphInvalid
* WorkflowDependencyCycle
* WorkflowStepNotReady
* WorkflowStepAlreadyDispatched
* WorkflowExecutionMismatch
* WorkflowApprovalRequired
* WorkflowApprovalInvalid
* WorkflowInputRequired
* WorkflowBlocked
* WorkflowCancellationInProgress
* WorkflowRecoveryRequired
* WorkflowReplanningRequired
* WorkflowCompletionInvalid
* WorkflowAlreadyTerminal
* WorkflowLeaseConflict

Exact contracts belong to API Specifications.

---

# 151. Example: Documentation Workflow

```text id="wf010"
Step 1: Create Markdown File
    |
    v
Step 2: Validate File Start and End
    |
    v
Step 3: Git Diff Check
    |
    v
Step 4: Commit
    |
    v
Step 5: Push
    |
    v
Step 6: Verify Local and Remote Hash
```

Each Step references a capability.

The Workflow does not hardcode Tool classes.

---

# 152. Example: Parallel Validation

```text id="wf011"
Generate File
    |
    +--> Markdown Check
    |
    +--> Link Check
    |
    +--> Architecture Consistency Check
              |
              v
         Commit Step
```

The Commit Step depends on all required validation Steps succeeding.

---

# 153. Example: Approval Gate

```text id="wf012"
Prepare Commit
    |
    v
Approval Gate: Push to main
    |
    +--> Approved
    |       |
    |       v
    |   Push Step
    |
    +--> Rejected
            |
            v
       Workflow Blocked or Cancelled
```

---

# 154. Example: Retry

```text id="wf013"
Build Step Executing
    |
    v
Transient Package Feed Failure
    |
    v
RetryPending
    |
    v
Retry Delay
    |
    v
Ready
    |
    v
New Execution
```

The prior Execution remains in history.

---

# 155. Example: Recovery

```text id="wf014"
Git Push Step
    |
    v
Connection Lost
    |
    v
Step Recovering
    |
    v
Inspect Remote Branch
    |
    +--> Commit Found
    |       |
    |       v
    |   Step Succeeded
    |
    +--> Commit Missing
            |
            v
        Retry Evaluation
```

---

# 156. Example: Replanning

```text id="wf015"
PowerPoint Validation Workflow
    |
    v
PowerPoint Tool Permanently Unavailable
    |
    v
Workflow Recovering
    |
    v
Current Plan Insufficient
    |
    v
Workflow Replanning
    |
    v
New Plan Uses Alternate Renderer
    |
    v
Replacement Workflow
```

---

# 157. Example: Suspension

```text id="wf016"
Workflow Running
    |
    v
Host Maintenance Requested
    |
    v
Workflow Suspending
    |
    v
Active Executions Reach Safe State
    |
    v
Workflow Suspended
    |
    v
Host Restarts
    |
    v
Workflow Resumed
```

---

# 158. Example: Cancellation

```text id="wf017"
Workflow Running
    |
    v
Task Cancellation Requested
    |
    v
Workflow Cancelling
    |
    +--> Pending Steps Cancelled
    +--> Queued Steps Cancelled
    +--> Active Executions Receive Cancellation
    |
    v
External State Verified
    |
    v
Workflow Cancelled
```

---

# 159. Example: Optional Step Failure

```text id="wf018"
Required Build Step Succeeded
    |
    +--> Optional Metrics Export Failed
    |
    v
Completion Policy
    |
    v
Workflow Completed with Warning
```

Optional failure remains visible.

---

# 160. Example: Required Step Failure

```text id="wf019"
Required Test Step Failed
    |
    v
Retry Exhausted
    |
    v
Recovery Unavailable
    |
    v
Workflow Failed
```

The Task decides whether to fail, replan, or create another Workflow.

---

# 161. Domain Test Scenarios

Required Workflow tests should cover:

* create Workflow from approved Plan
* reject unapproved Plan
* reject mismatched Plan version
* detect dependency cycle
* validate initially ready Steps
* queue ready Step
* reject non-ready dispatch
* attach Execution
* accept successful result
* require verification
* schedule retry
* reject retry after cancellation
* enter recovery
* block and unblock Step
* wait for approval
* handle approval expiration
* wait for input
* skip optional Step
* reject skipping required Step without waiver
* complete parallel fan-in
* suspend and resume
* cancel queued Steps
* preserve active unknown state
* complete Workflow
* reject completion with pending required Step
* fail Workflow
* supersede Workflow
* archive terminal Workflow
* reject stale version
* deduplicate result Event
* recover after restart

---

# 162. Architecture Tests

Architecture tests should verify:

* Workflow Domain does not reference Tool implementations.
* Workflow Domain does not invoke AI.
* Workflow Domain does not access storage directly.
* Workflow references capabilities, not Tool classes.
* Workflow does not mutate Task state.
* Workflow does not mutate Execution state.
* Approval state remains outside Workflow ownership.
* external SDK types do not appear in Workflow contracts.
* Tools do not call Workflow Aggregate directly.

---

# 163. Persistence Tests

Persistence tests should verify:

* Workflow round trip
* Step state preservation
* graph preservation
* active Execution reference
* approval reference
* retry schedule
* recovery history
* cancellation intent
* result
* version conflict
* transition history
* outbox atomicity
* lease behavior

---

# 164. Security Tests

Security tests should verify:

* unauthorized Workflow start denied
* protected capability requires approval
* revoked approval prevents dispatch
* cross-project Workflow access denied
* untrusted Tool capability not selected
* secret values excluded
* privileged recovery audited
* protected branch Step remains gated
* Frontier Step requires disclosure approval
* manual override requires authority

---

# 165. Recovery Tests

Recovery tests should verify:

* restart with queued Step
* restart while dispatching
* restart with active Execution
* duplicate dispatch response
* late result
* worker disconnect
* unknown Git push
* approval expired during suspension
* lease loss
* replacement Workflow creation
* incomplete cancellation

---

# 166. Migration Considerations

Workflow schema evolution must preserve:

* Workflow ID
* Task and Plan references
* Plan version
* current state
* Step IDs
* Plan Step mappings
* dependency graph
* Step states
* Execution references
* transition history
* retry history
* recovery history
* result
* version

Historical state meanings must not be reinterpreted silently.

---

# 167. Compatibility Considerations

Compatibility applies to:

* Workflow state names
* Step state names
* dependency types
* Event schemas
* command contracts
* query projections
* retry decisions
* recovery decisions
* approval-gate states
* Workflow result format

Changed state meaning is a breaking change.

---

# 168. Initial Implementation Baseline

The initial implementation should provide:

* Workflow Aggregate
* Workflow Step Entity
* Workflow ID
* Plan mapping
* dependency graph
* Workflow states
* Step states
* readiness evaluation
* queue and dispatch transitions
* active Execution reference
* result acceptance
* approval gate
* retry
* recovery
* suspension
* cancellation
* completion
* failure
* supersession
* optimistic concurrency
* transition history
* Workflow Events
* Workflow Repository port
* Domain tests

---

# 169. Future Evolution

Future Workflow capabilities may include:

* reusable Workflow templates
* dynamic Step expansion
* map-reduce patterns
* sub-Workflows
* distributed scheduling
* multi-user approval chains
* quorum approval
* advanced compensation
* policy-driven resource budgets
* deadline-aware scheduling
* Workflow simulation
* Workflow replay
* organizational Workflow libraries
* deterministic Workflow definitions

These additions must preserve Plan versioning, state ownership, and Human authority.

---

# 170. Out of Scope

This document does not select:

* Workflow framework
* scheduler product
* queue technology
* distributed lock product
* database
* ORM
* state-machine library
* Event Bus
* timer service
* retry library
* mediator
* serialization library
* exact lease duration
* exact queue priority algorithm
* exact worker protocol
* exact UI graph library

Those decisions belong to Specification, Development, Deployment, or ADR documents.

---

# 171. Traceability

## 171.1 Derived From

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

## 171.2 Referenced By

* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/`
* `docs/05-API/`
* `docs/06-Development/`
* `docs/07-ADR/`
* Workflow implementation
* Workflow Application Services
* scheduler
* Execution coordination
* persistence
* Workflow tests
* recovery services
* operations monitoring

---

# 172. References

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
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
