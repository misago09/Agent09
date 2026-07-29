# 0240-StateModel.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                      |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Document     | State Model                                                                                                                                                                                |
| Document ID  | ARC-0240                                                                                                                                                                                   |
| Version      | 1.0.0                                                                                                                                                                                      |
| Status       | Draft                                                                                                                                                                                      |
| Owner        | Agent09 Architecture Team                                                                                                                                                                  |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                 |

---

# 1. Purpose

This document defines the architectural state model of Agent09.

It establishes:

* The state-bearing entities in Agent09
* The owner of each state
* Valid state transitions
* Transition triggers
* Transition guards
* Terminal and recoverable states
* Cancellation and timeout behavior
* Failure and retry semantics
* Human approval states
* Local and Frontier AI escalation states
* State persistence requirements
* State correlation and traceability
* Cross-entity state consistency rules

The State Model ensures that Tasks, Workflows, Executions, Tool Invocations, and Escalations progress through explicit, valid, and traceable states.

---

# 2. Scope

This document defines state models for:

* Task
* Execution Plan
* Approval
* Workflow
* Workflow Step
* Execution
* Execution Attempt
* Tool
* Tool Invocation
* Reasoning Operation
* Model Invocation
* Escalation
* Context Preparation
* Memory Capture
* Knowledge Capture
* Application Lifecycle

The primary required state models are:

* Task State
* Workflow State
* Execution State
* Tool Invocation State
* Escalation State

Supporting state models are included where required to preserve consistency across the architecture.

This document does not define:

* Concrete enum declarations
* Database schemas
* Event serialization
* API request or response structures
* User interface presentation
* Workflow-specific business rules
* Tool-specific internal state
* Exact timeout values
* Exact retry counts
* Provider-specific error codes
* Persistence implementation

Those concerns belong to Domain, Specification, API, and implementation documents.

---

# 3. State Model Principles

## 3.1 State Is Explicit

Every state-bearing entity must expose an explicit state.

Agent09 must not infer critical state solely from:

* Log text
* Missing records
* Process existence
* Tool output strings
* AI-generated descriptions
* Unstructured metadata

## 3.2 State Has One Owner

Only the component that owns an entity may change its state.

| Entity              | State Owner                                   |
| ------------------- | --------------------------------------------- |
| Application         | Agent09 Host                                  |
| Task                | Task Manager                                  |
| Context Preparation | Context Manager                               |
| Reasoning Operation | Reasoning Engine                              |
| Model Invocation    | Reasoning Engine                              |
| Escalation          | Reasoning Engine                              |
| Execution Plan      | Planner                                       |
| Approval            | Approval authority or owning approval service |
| Workflow            | Workflow Engine                               |
| Workflow Step       | Workflow Engine                               |
| Execution           | Execution Engine                              |
| Execution Attempt   | Execution Engine                              |
| Tool                | Tool Host                                     |
| Tool Invocation     | Tool Host                                     |
| Memory Capture      | Memory Manager                                |
| Knowledge Capture   | Knowledge Manager                             |

A component may request a state transition but must not directly mutate another component's state.

## 3.3 Transitions Are Validated

Every transition must define:

* Current state
* Trigger
* Guard conditions
* Target state
* Side effects
* Emitted event
* Persistence requirement
* Failure behavior

Invalid transitions are rejected and recorded.

## 3.4 State Changes Are Atomic Within Ownership Boundaries

A component must update its owned state consistently.

Where durable persistence is required, the state change and its required metadata should be committed atomically within the owner's storage boundary.

## 3.5 State History Is Preserved

State changes must preserve:

* Previous state
* New state
* Trigger
* Timestamp
* Actor or component
* Correlation identifiers
* Causation identifier
* Reason
* Related error where applicable
* Approval reference where applicable

## 3.6 Terminal State Is Explicit

An entity in a terminal state does not transition further unless the state model explicitly defines reopening, resumption, or recovery.

Terminal states are not deleted merely because processing is complete.

## 3.7 Cancellation Is Not Failure

Cancellation represents an intentional request to stop work.

Cancellation must remain distinct from:

* Failure
* Timeout
* Rejection
* Pause
* Suspension

## 3.8 Timeout Is Not Cancellation

Timeout means an operation exceeded its allowed duration.

A timeout may cause a cancellation request, but its final classification remains timeout unless policy explicitly determines otherwise.

## 3.9 Rejection Is Not Failure

A Human or policy rejection means the requested action was not authorized or accepted.

It is not an infrastructure failure.

## 3.10 Retry Creates a New Attempt

Retry does not erase previous attempts.

The parent operation retains its identity.

Each retry receives a new attempt identity.

## 3.11 Recovery Preserves History

Recovery does not rewrite the original failure as success.

The original failure and the successful recovery are both retained.

## 3.12 Human Authority Is Final

Human approval, rejection, cancellation, and redirection affect state only through defined transitions.

Agent09 must not invent or infer Human approval.

---

# 4. State Categories

Agent09 states are grouped into the following categories.

## 4.1 Initial State

The entity exists but processing has not started.

Examples:

* Task `Created`
* Workflow `Created`
* Execution `Queued`
* Tool Invocation `Created`

## 4.2 Active State

The entity is currently being processed.

Examples:

* Task `InProgress`
* Workflow `Running`
* Execution `Running`
* Reasoning Operation `Running`

## 4.3 Waiting State

The entity cannot proceed until an external condition is satisfied.

Examples:

* `AwaitingApproval`
* `WaitingForDependency`
* `WaitingForTool`
* `WaitingForHuman`
* `RetryScheduled`

## 4.4 Suspended State

Processing has been intentionally paused while preserving resumable state.

Examples:

* Workflow `Paused`
* Workflow `Suspended`
* Task `Blocked`

## 4.5 Successful Terminal State

The entity completed its intended operation.

Examples:

* Task `Completed`
* Workflow `Completed`
* Execution `Succeeded`
* Tool Invocation `Succeeded`

## 4.6 Unsuccessful Terminal State

The entity ended without completing its intended operation.

Examples:

* `Failed`
* `Cancelled`
* `TimedOut`
* `Rejected`
* `Abandoned`

## 4.7 Degraded State

The entity remains available but cannot provide its full capability.

Examples:

* Tool `Degraded`
* Application `Degraded`
* Knowledge index `Stale`

---

# 5. State Transition Record

Every state transition should produce a State Transition Record.

The record includes:

| Field          | Description                                            |
| -------------- | ------------------------------------------------------ |
| Transition ID  | Unique transition identifier                           |
| Entity Type    | Task, Workflow, Execution, Tool Invocation, and others |
| Entity ID      | Identifier of the affected entity                      |
| Previous State | State before transition                                |
| New State      | State after transition                                 |
| Trigger        | Command, Event, timeout, policy, or Human action       |
| Reason         | Human-readable transition reason                       |
| Timestamp      | Transition time                                        |
| Actor          | Human, component, Tool, or policy                      |
| Correlation ID | End-to-end correlation                                 |
| Causation ID   | Operation that caused the transition                   |
| Attempt ID     | Retry or invocation attempt where applicable           |
| Approval ID    | Approval reference where applicable                    |
| Error ID       | Structured error reference where applicable            |
| Metadata       | Additional non-authoritative transition data           |

State transition records are immutable.

---

# 6. Task State Model

## 6.1 Purpose

The Task State Model represents the lifecycle of Human-directed engineering work.

The Task Manager owns Task state.

## 6.2 Task States

| State              | Category              | Description                                             |
| ------------------ | --------------------- | ------------------------------------------------------- |
| `Created`          | Initial               | Task exists but has not been prepared for execution     |
| `Ready`            | Waiting               | Task has sufficient information and may begin           |
| `InProgress`       | Active                | Task is actively being processed                        |
| `AwaitingApproval` | Waiting               | Task cannot continue without Human or policy approval   |
| `Blocked`          | Suspended             | Task cannot proceed because of an unresolved blocker    |
| `Paused`           | Suspended             | Task processing was intentionally paused                |
| `Completed`        | Successful Terminal   | Task acceptance criteria were satisfied                 |
| `Failed`           | Unsuccessful Terminal | Task could not be completed                             |
| `Cancelled`        | Unsuccessful Terminal | Task was intentionally cancelled                        |
| `Rejected`         | Unsuccessful Terminal | Task or requested outcome was rejected before execution |
| `Abandoned`        | Unsuccessful Terminal | Task was intentionally discontinued without completion  |

## 6.3 Task State Diagram

```text
Created
   |
   +--> Ready
   |      |
   |      +--> InProgress
   |              |
   |              +--> AwaitingApproval
   |              |          |
   |              |          +--> InProgress
   |              |          +--> Rejected
   |              |          +--> Cancelled
   |              |
   |              +--> Blocked
   |              |      |
   |              |      +--> InProgress
   |              |      +--> Cancelled
   |              |      +--> Failed
   |              |
   |              +--> Paused
   |              |      |
   |              |      +--> InProgress
   |              |      +--> Cancelled
   |              |
   |              +--> Completed
   |              +--> Failed
   |              +--> Cancelled
   |
   +--> Rejected
   +--> Cancelled
   +--> Abandoned
```

## 6.4 Task Transition Table

| Current State      | Trigger                         | Guard                                 | Target State       |
| ------------------ | ------------------------------- | ------------------------------------- | ------------------ |
| `Created`          | Task validated                  | Required intent exists                | `Ready`            |
| `Created`          | Human rejects Task              | Authorized Human                      | `Rejected`         |
| `Created`          | Cancellation requested          | Authorized requester                  | `Cancelled`        |
| `Created`          | Task intentionally discontinued | Authorized requester                  | `Abandoned`        |
| `Ready`            | Work starts                     | Required context and policy available | `InProgress`       |
| `Ready`            | Approval required before work   | Approval policy applies               | `AwaitingApproval` |
| `Ready`            | Cancellation requested          | Authorized requester                  | `Cancelled`        |
| `InProgress`       | Approval required               | Active work reaches approval gate     | `AwaitingApproval` |
| `InProgress`       | Blocker detected                | Blocker prevents progress             | `Blocked`          |
| `InProgress`       | Pause requested                 | Task is pausable                      | `Paused`           |
| `InProgress`       | Acceptance criteria satisfied   | Completion validated                  | `Completed`        |
| `InProgress`       | Unrecoverable failure           | Recovery exhausted or prohibited      | `Failed`           |
| `InProgress`       | Cancellation completed          | Cancellation was requested            | `Cancelled`        |
| `AwaitingApproval` | Approval granted                | Approval valid for current scope      | `InProgress`       |
| `AwaitingApproval` | Approval rejected               | Authorized decision                   | `Rejected`         |
| `AwaitingApproval` | Cancellation requested          | Authorized requester                  | `Cancelled`        |
| `Blocked`          | Blocker resolved                | Required condition restored           | `InProgress`       |
| `Blocked`          | Blocker becomes permanent       | Recovery unavailable                  | `Failed`           |
| `Blocked`          | Cancellation requested          | Authorized requester                  | `Cancelled`        |
| `Paused`           | Resume requested                | Task remains valid                    | `InProgress`       |
| `Paused`           | Cancellation requested          | Authorized requester                  | `Cancelled`        |

## 6.5 Task Completion Rules

A Task may enter `Completed` only when:

* Required Workflows reached acceptable terminal states
* Required acceptance criteria are satisfied
* Required Human review is complete
* Required approvals are present
* Required external effects are confirmed
* No blocking failure remains unresolved

A local Git commit alone does not complete a Task when remote push is part of the acceptance criteria.

## 6.6 Task Failure Rules

A Task may enter `Failed` when:

* A required Workflow fails permanently
* Required capability is unavailable
* Required context cannot be obtained
* Recovery policy is exhausted
* A mandatory security constraint blocks completion
* A required external system remains unavailable
* Required acceptance criteria cannot be satisfied

## 6.7 Task Cancellation Rules

* Cancellation intent is recorded immediately.
* Downstream cancellation may take time.
* Task state becomes `Cancelled` only after required cancellation handling is complete or the system determines that no further work will be performed.
* Partial external side effects remain recorded.
* Completed child Tasks are not rewritten as cancelled.

## 6.8 Parent and Child Task Rules

A parent Task may remain `InProgress` while child Tasks run.

A parent Task may complete only when required child Tasks are complete.

Optional child Task failure does not necessarily fail the parent Task.

Parent and child cancellation behavior is governed by Task policy.

---

# 7. Execution Plan State Model

## 7.1 Purpose

The Execution Plan State Model represents the lifecycle of a plan produced by the Planner.

The Planner owns Execution Plan state until approval.

## 7.2 Execution Plan States

| State              | Description                                 |
| ------------------ | ------------------------------------------- |
| `Draft`            | Plan is being constructed                   |
| `Validating`       | Structural and policy validation is running |
| `Invalid`          | Plan failed validation                      |
| `AwaitingApproval` | Plan requires approval                      |
| `Approved`         | Plan is approved for Workflow creation      |
| `Rejected`         | Plan was rejected                           |
| `Superseded`       | A newer plan version replaced this plan     |
| `Consumed`         | Workflow was created from the approved plan |
| `Cancelled`        | Plan was withdrawn before use               |

## 7.3 Execution Plan State Diagram

```text
Draft
  |
  v
Validating
  |
  +--> Invalid
  |       |
  |       +--> Draft
  |       +--> Cancelled
  |
  +--> AwaitingApproval
  |       |
  |       +--> Approved
  |       +--> Rejected
  |       +--> Superseded
  |       +--> Cancelled
  |
  +--> Approved
          |
          +--> Consumed
          +--> Superseded
          +--> Cancelled
```

## 7.4 Plan Rules

* An approved plan is immutable.
* Replanning creates a new plan version.
* A material change invalidates prior approval.
* Only an `Approved` plan may create a Workflow.
* A `Consumed` plan remains traceable to its Workflow.
* A `Superseded` plan is retained but cannot start a new Workflow.

---

# 8. Approval State Model

## 8.1 Purpose

The Approval State Model represents explicit authorization for a defined action and scope.

## 8.2 Approval States

| State       | Description                               |
| ----------- | ----------------------------------------- |
| `Requested` | Approval request exists                   |
| `Pending`   | Approval is awaiting decision             |
| `Approved`  | Requested scope is authorized             |
| `Rejected`  | Requested scope is not authorized         |
| `Modified`  | Approver requested a material change      |
| `Expired`   | Approval validity period ended            |
| `Revoked`   | Previously granted approval was withdrawn |
| `Cancelled` | Approval request was withdrawn            |

## 8.3 Approval State Diagram

```text
Requested
   |
   v
Pending
   |
   +--> Approved
   |      |
   |      +--> Expired
   |      +--> Revoked
   |
   +--> Rejected
   +--> Modified
   +--> Expired
   +--> Cancelled
```

## 8.4 Approval Rules

* Approval is valid only for the described scope.
* Approval includes an approver identity.
* Approval may include an expiration time.
* Material plan changes require a new approval.
* Revoked approval cannot authorize new work.
* Work already completed under valid approval remains part of the audit history.
* Agent09 never assumes approval.

---

# 9. Workflow State Model

## 9.1 Purpose

The Workflow State Model represents the lifecycle of coordinated execution.

The Workflow Engine owns Workflow state.

## 9.2 Workflow States

| State                  | Category              | Description                                                            |
| ---------------------- | --------------------- | ---------------------------------------------------------------------- |
| `Created`              | Initial               | Workflow instance exists                                               |
| `Ready`                | Waiting               | Workflow passed validation and may start                               |
| `Running`              | Active                | Workflow is coordinating active or eligible Steps                      |
| `AwaitingApproval`     | Waiting               | Workflow is blocked at an approval gate                                |
| `WaitingForDependency` | Waiting               | Required predecessor or external dependency is incomplete              |
| `WaitingForTool`       | Waiting               | Required Tool capability is unavailable                                |
| `Paused`               | Suspended             | Workflow was intentionally paused                                      |
| `Suspended`            | Suspended             | Workflow stopped because runtime continuation is unsafe or unavailable |
| `Recovering`           | Active                | Workflow is executing a recovery path                                  |
| `Replanning`           | Active                | Workflow awaits or processes a replacement plan                        |
| `Cancelling`           | Active                | Workflow is propagating cancellation                                   |
| `Completed`            | Successful Terminal   | Required Steps and acceptance criteria succeeded                       |
| `Failed`               | Unsuccessful Terminal | Workflow cannot continue or recover                                    |
| `Cancelled`            | Unsuccessful Terminal | Workflow cancellation completed                                        |
| `Rejected`             | Unsuccessful Terminal | Required approval was rejected                                         |
| `Abandoned`            | Unsuccessful Terminal | Workflow was intentionally discontinued                                |

## 9.3 Workflow State Diagram

```text
Created
   |
   v
Ready
   |
   +--> Running
   |      |
   |      +--> AwaitingApproval
   |      |          |
   |      |          +--> Running
   |      |          +--> Rejected
   |      |          +--> Cancelling
   |      |
   |      +--> WaitingForDependency
   |      |          |
   |      |          +--> Running
   |      |          +--> Failed
   |      |
   |      +--> WaitingForTool
   |      |          |
   |      |          +--> Running
   |      |          +--> Replanning
   |      |          +--> Failed
   |      |
   |      +--> Paused
   |      |      |
   |      |      +--> Running
   |      |      +--> Cancelling
   |      |
   |      +--> Suspended
   |      |      |
   |      |      +--> Running
   |      |      +--> Recovering
   |      |      +--> Failed
   |      |
   |      +--> Recovering
   |      |      |
   |      |      +--> Running
   |      |      +--> Replanning
   |      |      +--> Failed
   |      |
   |      +--> Replanning
   |      |      |
   |      |      +--> Running
   |      |      +--> Failed
   |      |
   |      +--> Cancelling
   |      |      |
   |      |      +--> Cancelled
   |      |      +--> Failed
   |      |
   |      +--> Completed
   |      +--> Failed
   |
   +--> Cancelling
   +--> Rejected
   +--> Abandoned
```

## 9.4 Workflow Transition Table

| Current State          | Trigger                                | Guard                                | Target State           |
| ---------------------- | -------------------------------------- | ------------------------------------ | ---------------------- |
| `Created`              | Workflow validated                     | Approved plan exists                 | `Ready`                |
| `Created`              | Validation fails permanently           | Invalid Workflow                     | `Failed`               |
| `Created`              | Workflow withdrawn                     | Authorized request                   | `Abandoned`            |
| `Ready`                | Start requested                        | Preconditions satisfied              | `Running`              |
| `Ready`                | Approval required                      | Approval gate before start           | `AwaitingApproval`     |
| `Ready`                | Cancellation requested                 | Authorized requester                 | `Cancelling`           |
| `Running`              | Approval gate reached                  | Approval required                    | `AwaitingApproval`     |
| `Running`              | Dependency incomplete                  | Required dependency pending          | `WaitingForDependency` |
| `Running`              | Required Tool unavailable              | No valid Tool available              | `WaitingForTool`       |
| `Running`              | Pause requested                        | Active Steps can pause or stop       | `Paused`               |
| `Running`              | Runtime becomes unsafe                 | Durable state available              | `Suspended`            |
| `Running`              | Recoverable Step failure               | Recovery path exists                 | `Recovering`           |
| `Running`              | Replanning required                    | Plan invalidated or insufficient     | `Replanning`           |
| `Running`              | Cancellation requested                 | Authorized requester                 | `Cancelling`           |
| `Running`              | Completion criteria met                | Required Steps complete              | `Completed`            |
| `Running`              | Unrecoverable failure                  | No valid recovery                    | `Failed`               |
| `AwaitingApproval`     | Approval granted                       | Scope matches current plan           | `Running`              |
| `AwaitingApproval`     | Approval rejected                      | Authorized decision                  | `Rejected`             |
| `AwaitingApproval`     | Cancellation requested                 | Authorized requester                 | `Cancelling`           |
| `WaitingForDependency` | Dependency satisfied                   | Required result available            | `Running`              |
| `WaitingForDependency` | Dependency failed permanently          | No alternative path                  | `Failed`               |
| `WaitingForTool`       | Tool becomes available                 | Capability matches                   | `Running`              |
| `WaitingForTool`       | Alternative plan required              | Replanning allowed                   | `Replanning`           |
| `WaitingForTool`       | Tool unavailable permanently           | No alternative                       | `Failed`               |
| `Paused`               | Resume requested                       | Workflow remains valid               | `Running`              |
| `Paused`               | Cancellation requested                 | Authorized requester                 | `Cancelling`           |
| `Suspended`            | Runtime restored                       | Resume is safe                       | `Running`              |
| `Suspended`            | Recovery required                      | Recovery path exists                 | `Recovering`           |
| `Suspended`            | Recovery impossible                    | Durable state insufficient           | `Failed`               |
| `Recovering`           | Recovery succeeds                      | Failed condition resolved            | `Running`              |
| `Recovering`           | New plan required                      | Replanning allowed                   | `Replanning`           |
| `Recovering`           | Recovery exhausted                     | No further recovery                  | `Failed`               |
| `Replanning`           | New plan approved                      | Plan compatible with Workflow        | `Running`              |
| `Replanning`           | Replanning fails                       | No usable plan                       | `Failed`               |
| `Cancelling`           | Active work stopped                    | Cancellation complete                | `Cancelled`            |
| `Cancelling`           | Cancellation handling fails critically | Workflow cannot determine safe state | `Failed`               |

## 9.5 Workflow Completion Rules

A Workflow may enter `Completed` only when:

* All required Steps reached successful terminal states
* Optional failed Steps are permitted by policy
* Required compensation completed
* Required acceptance criteria passed
* Required external effects were confirmed
* No active Execution remains
* No pending approval remains
* Final Workflow result is persisted

## 9.6 Workflow Suspension Rules

`Suspended` is used when:

* The process is shutting down
* Durable continuation is required
* An external dependency becomes uncertain
* Active state cannot safely continue
* Manual recovery is required
* A Tool or provider loses connectivity during a non-idempotent operation

Suspension differs from pause because it is caused by runtime safety or recoverability concerns.

---

# 10. Workflow Step State Model

## 10.1 Purpose

The Workflow Step State Model represents one unit of coordinated Workflow work.

The Workflow Engine owns Workflow Step state.

## 10.2 Workflow Step States

| State              | Description                               |
| ------------------ | ----------------------------------------- |
| `Pending`          | Step exists but is not yet eligible       |
| `Ready`            | Dependencies and conditions are satisfied |
| `AwaitingApproval` | Step requires approval                    |
| `Scheduled`        | Step was selected for execution           |
| `Running`          | Execution is active                       |
| `WaitingForRetry`  | Retry is scheduled                        |
| `Recovering`       | Step recovery is active                   |
| `Skipped`          | Step was intentionally not executed       |
| `Succeeded`        | Step completed successfully               |
| `Failed`           | Step failed permanently                   |
| `Cancelled`        | Step cancellation completed               |
| `TimedOut`         | Step exceeded its execution deadline      |
| `Rejected`         | Step approval was rejected                |

## 10.3 Workflow Step State Diagram

```text
Pending
   |
   +--> Ready
   |      |
   |      +--> AwaitingApproval
   |      |          |
   |      |          +--> Ready
   |      |          +--> Rejected
   |      |
   |      +--> Scheduled
   |      |      |
   |      |      +--> Running
   |      |      +--> Cancelled
   |      |
   |      +--> Skipped
   |
   +--> Cancelled

Running
   |
   +--> Succeeded
   +--> WaitingForRetry
   |          |
   |          +--> Scheduled
   |          +--> Failed
   |
   +--> Recovering
   |          |
   |          +--> Ready
   |          +--> Failed
   |
   +--> Failed
   +--> Cancelled
   +--> TimedOut
```

## 10.4 Step Rules

* `Pending` Steps are not dispatchable.
* `Ready` Steps are eligible but not necessarily scheduled.
* `Scheduled` indicates a dispatch decision.
* `Running` requires an associated Execution.
* Retry creates a new Execution Attempt.
* `Skipped` requires an explicit plan or policy reason.
* Required Step failure prevents Workflow completion unless recovery or replanning changes the plan.
* Step state does not replace Execution state.

---

# 11. Execution State Model

## 11.1 Purpose

The Execution State Model represents one Workflow Step execution across one or more attempts.

The Execution Engine owns Execution state.

## 11.2 Execution States

| State             | Category              | Description                                                        |
| ----------------- | --------------------- | ------------------------------------------------------------------ |
| `Created`         | Initial               | Execution context exists                                           |
| `Queued`          | Waiting               | Execution awaits capacity                                          |
| `Preparing`       | Active                | Inputs, Tool capability, policy, and resources are being prepared  |
| `Running`         | Active                | A Tool Invocation or execution operation is active                 |
| `WaitingForRetry` | Waiting               | Retry delay or policy decision is pending                          |
| `Cancelling`      | Active                | Cancellation is being propagated                                   |
| `Succeeded`       | Successful Terminal   | Execution completed successfully                                   |
| `Failed`          | Unsuccessful Terminal | Execution failed permanently                                       |
| `Cancelled`       | Unsuccessful Terminal | Execution cancellation completed                                   |
| `TimedOut`        | Unsuccessful Terminal | Execution exceeded its deadline                                    |
| `Rejected`        | Unsuccessful Terminal | Execution was denied by policy                                     |
| `Abandoned`       | Unsuccessful Terminal | Execution was discontinued because its parent state became invalid |

## 11.3 Execution State Diagram

```text
Created
   |
   v
Queued
   |
   +--> Preparing
   |       |
   |       +--> Running
   |       +--> Rejected
   |       +--> Failed
   |       +--> Cancelling
   |
   +--> Cancelling
   +--> Abandoned

Running
   |
   +--> Succeeded
   +--> WaitingForRetry
   |          |
   |          +--> Preparing
   |          +--> Failed
   |          +--> Cancelling
   |
   +--> Cancelling
   |          |
   |          +--> Cancelled
   |          +--> Failed
   |
   +--> Failed
   +--> TimedOut
   +--> Rejected
```

## 11.4 Execution Transition Table

| Current State     | Trigger                              | Guard                                 | Target State      |
| ----------------- | ------------------------------------ | ------------------------------------- | ----------------- |
| `Created`         | Enqueue requested                    | Execution context valid               | `Queued`          |
| `Queued`          | Capacity available                   | Concurrency and resource policy allow | `Preparing`       |
| `Queued`          | Cancellation requested               | Parent permits cancellation           | `Cancelling`      |
| `Queued`          | Parent Workflow invalidated          | Execution not started                 | `Abandoned`       |
| `Preparing`       | Inputs and Tool resolved             | Policies pass                         | `Running`         |
| `Preparing`       | Policy denies execution              | Denial is final                       | `Rejected`        |
| `Preparing`       | Preparation fails                    | Retry unavailable                     | `Failed`          |
| `Preparing`       | Cancellation requested               | Cancellation accepted                 | `Cancelling`      |
| `Running`         | Operation succeeds                   | Output validates                      | `Succeeded`       |
| `Running`         | Retryable failure                    | Retry policy permits                  | `WaitingForRetry` |
| `Running`         | Permanent failure                    | Retry prohibited or exhausted         | `Failed`          |
| `Running`         | Deadline exceeded                    | Timeout policy triggered              | `TimedOut`        |
| `Running`         | Cancellation requested               | Active operation cancellable          | `Cancelling`      |
| `Running`         | Security policy rejects continuation | Policy decision final                 | `Rejected`        |
| `WaitingForRetry` | Retry delay completed                | Retry remains valid                   | `Preparing`       |
| `WaitingForRetry` | Retry no longer allowed              | Retry policy changed or exhausted     | `Failed`          |
| `WaitingForRetry` | Cancellation requested               | Authorized requester                  | `Cancelling`      |
| `Cancelling`      | Active operations stopped            | Cancellation handling complete        | `Cancelled`       |
| `Cancelling`      | Cancellation handling fails          | Safe state unavailable                | `Failed`          |

## 11.5 Execution Success Rules

Execution succeeds only when:

* Tool Invocation or internal execution operation reports success
* Required output validation passes
* Required artifacts exist
* No timeout occurred
* No cancellation completed
* No policy violation remains
* The final attempt result is persisted

## 11.6 Execution Failure Classification

An Execution failure includes a classification:

| Classification      | Meaning                                        |
| ------------------- | ---------------------------------------------- |
| `Transient`         | Retry may succeed without material plan change |
| `Permanent`         | Same execution should not be retried unchanged |
| `InvalidInput`      | Execution input is invalid                     |
| `InvalidOutput`     | Tool output failed validation                  |
| `Unauthorized`      | Required authority is missing                  |
| `PolicyRejected`    | Policy prohibits execution                     |
| `Unavailable`       | Tool or external system unavailable            |
| `Conflict`          | External state changed or conflicted           |
| `ResourceExhausted` | Required resources unavailable                 |
| `Unknown`           | Failure could not be classified safely         |

Unknown failures are not assumed to be transient.

---

# 12. Execution Attempt State Model

## 12.1 Purpose

An Execution Attempt represents one concrete attempt within an Execution.

## 12.2 Execution Attempt States

| State       | Description                                     |
| ----------- | ----------------------------------------------- |
| `Created`   | Attempt exists                                  |
| `Starting`  | Resources and Tool invocation are starting      |
| `Running`   | Attempt is active                               |
| `Succeeded` | Attempt succeeded                               |
| `Failed`    | Attempt failed                                  |
| `Cancelled` | Attempt was cancelled                           |
| `TimedOut`  | Attempt timed out                               |
| `Rejected`  | Attempt was rejected before or during execution |

## 12.3 Attempt Rules

* Every retry creates a new Attempt.
* Attempt numbers increase monotonically within an Execution.
* A completed Attempt is immutable.
* Execution may succeed after earlier Attempts failed.
* Attempt history is included in diagnostic and review output.
* A new Attempt may use modified input only when the change is recorded.

---

# 13. Tool State Model

## 13.1 Purpose

The Tool State Model represents Tool registration, availability, health, and lifecycle.

The Tool Host owns Tool state.

## 13.2 Tool States

| State          | Description                                                |
| -------------- | ---------------------------------------------------------- |
| `Discovered`   | Tool package or endpoint was found                         |
| `Validating`   | Tool descriptor and requirements are being validated       |
| `Registered`   | Tool is registered but not necessarily initialized         |
| `Initializing` | Tool lifecycle initialization is running                   |
| `Available`    | Tool can accept supported invocations                      |
| `Degraded`     | Tool remains usable with reduced capability or reliability |
| `Unavailable`  | Tool cannot currently accept invocations                   |
| `Stopping`     | Tool is shutting down                                      |
| `Removed`      | Tool is no longer registered                               |
| `Invalid`      | Tool failed validation                                     |
| `Failed`       | Tool lifecycle failed permanently                          |

## 13.3 Tool State Diagram

```text
Discovered
   |
   v
Validating
   |
   +--> Registered
   |       |
   |       v
   |   Initializing
   |       |
   |       +--> Available
   |       |       |
   |       |       +--> Degraded
   |       |       |       |
   |       |       |       +--> Available
   |       |       |       +--> Unavailable
   |       |       |
   |       |       +--> Unavailable
   |       |       |       |
   |       |       |       +--> Initializing
   |       |       |       +--> Removed
   |       |       |
   |       |       +--> Stopping
   |       |               |
   |       |               +--> Removed
   |       |
   |       +--> Failed
   |
   +--> Invalid
```

## 13.4 Tool Availability Rules

A Tool is `Available` only when:

* Registration validation passed
* Required Configuration is valid
* Required permissions are available
* Required external dependencies are reachable or ready
* Tool health meets policy
* Tool is not stopping

A `Degraded` Tool may be selected only when capability and policy allow.

An `Unavailable` Tool is excluded from normal capability resolution.

---

# 14. Tool Invocation State Model

## 14.1 Purpose

The Tool Invocation State Model represents one concrete call from the Tool Host to a Tool.

The Tool Host owns Tool Invocation state.

## 14.2 Tool Invocation States

| State         | Category              | Description                                                       |
| ------------- | --------------------- | ----------------------------------------------------------------- |
| `Created`     | Initial               | Invocation request exists                                         |
| `Validating`  | Active                | Request, authorization, and Tool availability are being validated |
| `Queued`      | Waiting               | Invocation awaits Tool or resource capacity                       |
| `Starting`    | Active                | Tool resources are being acquired                                 |
| `Running`     | Active                | Tool operation is active                                          |
| `Cancelling`  | Active                | Cancellation is being propagated                                  |
| `Succeeded`   | Successful Terminal   | Tool operation completed successfully                             |
| `Failed`      | Unsuccessful Terminal | Tool operation failed                                             |
| `Cancelled`   | Unsuccessful Terminal | Tool operation was cancelled                                      |
| `TimedOut`    | Unsuccessful Terminal | Tool operation exceeded its deadline                              |
| `Rejected`    | Unsuccessful Terminal | Invocation was rejected by authorization or policy                |
| `Unavailable` | Unsuccessful Terminal | Required Tool capability was unavailable                          |
| `Unknown`     | Unsuccessful Terminal | Final external state could not be determined safely               |

## 14.3 Tool Invocation State Diagram

```text
Created
   |
   v
Validating
   |
   +--> Queued
   |       |
   |       v
   |    Starting
   |       |
   |       +--> Running
   |       |       |
   |       |       +--> Succeeded
   |       |       +--> Failed
   |       |       +--> TimedOut
   |       |       +--> Cancelling
   |       |               |
   |       |               +--> Cancelled
   |       |               +--> Failed
   |       |               +--> Unknown
   |       |
   |       +--> Failed
   |       +--> Unavailable
   |
   +--> Rejected
   +--> Unavailable
   +--> Failed
```

## 14.4 Tool Invocation Transition Table

| Current State | Trigger                        | Guard                                     | Target State  |
| ------------- | ------------------------------ | ----------------------------------------- | ------------- |
| `Created`     | Validation starts              | Request complete                          | `Validating`  |
| `Validating`  | Validation passes              | Authorized Tool available                 | `Queued`      |
| `Validating`  | Authorization denied           | Policy decision final                     | `Rejected`    |
| `Validating`  | Tool unavailable               | No valid Tool instance                    | `Unavailable` |
| `Validating`  | Request invalid                | Retry not applicable                      | `Failed`      |
| `Queued`      | Capacity available             | Tool accepts invocation                   | `Starting`    |
| `Queued`      | Tool becomes unavailable       | No alternative instance                   | `Unavailable` |
| `Queued`      | Cancellation requested         | Invocation not started                    | `Cancelled`   |
| `Starting`    | Tool confirms start            | Invocation handle exists                  | `Running`     |
| `Starting`    | Tool start fails               | Failure classified                        | `Failed`      |
| `Starting`    | Tool disappears                | Availability lost                         | `Unavailable` |
| `Running`     | Tool reports success           | Output validates                          | `Succeeded`   |
| `Running`     | Tool reports failure           | Failure classified                        | `Failed`      |
| `Running`     | Timeout reached                | Deadline exceeded                         | `TimedOut`    |
| `Running`     | Cancellation requested         | Tool supports cancellation or termination | `Cancelling`  |
| `Cancelling`  | Tool confirms cancellation     | External effect understood                | `Cancelled`   |
| `Cancelling`  | Cancellation fails             | Failure understood                        | `Failed`      |
| `Cancelling`  | Final external state uncertain | Cannot safely classify                    | `Unknown`     |

## 14.5 Unknown Tool Invocation State

`Unknown` is used when Agent09 cannot determine whether an external side effect occurred.

Examples:

* Network connection breaks during remote push
* Tool process crashes after sending a non-idempotent request
* External application hangs after a save command
* Remote service returns no response after accepting a request

An `Unknown` invocation must not be retried automatically unless an external-state inspection proves retry safety.

---

# 15. Context Preparation State Model

## 15.1 Context Preparation States

| State               | Description                                     |
| ------------------- | ----------------------------------------------- |
| `Created`           | Context request exists                          |
| `Retrieving`        | Sources are being retrieved                     |
| `Filtering`         | Access and relevance policies are applied       |
| `Compressing`       | Context is being summarized or reduced          |
| `Validating`        | Required sources and token budget are validated |
| `Prepared`          | Context Package is complete                     |
| `PartiallyPrepared` | Optional sources were omitted                   |
| `Failed`            | Required Context could not be prepared          |
| `Cancelled`         | Context preparation was cancelled               |

## 15.2 State Diagram

```text
Created
   |
   v
Retrieving
   |
   +--> Filtering
   |       |
   |       +--> Compressing
   |       |       |
   |       |       v
   |       |    Validating
   |       |
   |       +--> Validating
   |
   +--> Failed
   +--> Cancelled

Validating
   |
   +--> Prepared
   +--> PartiallyPrepared
   +--> Failed
```

## 15.3 Context Rules

* `PartiallyPrepared` is allowed only when omitted sources are optional.
* Required-source failure results in `Failed`.
* Context provenance is finalized before `Prepared`.
* Prepared Context Packages are immutable.
* A new context version creates a new Context Preparation operation.

---

# 16. Reasoning Operation State Model

## 16.1 Purpose

The Reasoning Operation State Model represents a complete AI reasoning operation across one or more model invocations.

The Reasoning Engine owns Reasoning Operation state.

## 16.2 Reasoning Operation States

| State                        | Description                                                    |
| ---------------------------- | -------------------------------------------------------------- |
| `Created`                    | Reasoning request exists                                       |
| `Preparing`                  | Prompt, provider requirements, and policies are being prepared |
| `RunningLocal`               | Local AI reasoning is active                                   |
| `Validating`                 | Model output is being validated                                |
| `WaitingForRetry`            | A new Local attempt is scheduled                               |
| `EvaluatingEscalation`       | Escalation policy is being evaluated                           |
| `AwaitingEscalationApproval` | Human approval is required                                     |
| `RunningFrontier`            | Frontier AI reasoning is active                                |
| `Succeeded`                  | Validated reasoning result is available                        |
| `Failed`                     | Reasoning failed permanently                                   |
| `Cancelled`                  | Reasoning was cancelled                                        |
| `TimedOut`                   | Reasoning exceeded its deadline                                |
| `Rejected`                   | Reasoning or disclosure was rejected                           |

## 16.3 Reasoning State Diagram

```text
Created
   |
   v
Preparing
   |
   +--> RunningLocal
   |       |
   |       v
   |    Validating
   |       |
   |       +--> Succeeded
   |       +--> WaitingForRetry
   |       |       |
   |       |       +--> RunningLocal
   |       |
   |       +--> EvaluatingEscalation
   |               |
   |               +--> RunningFrontier
   |               |       |
   |               |       v
   |               |    Validating
   |               |
   |               +--> AwaitingEscalationApproval
   |               |       |
   |               |       +--> RunningFrontier
   |               |       +--> Rejected
   |               |
   |               +--> Failed
   |
   +--> Rejected
   +--> Failed
   +--> Cancelled
```

## 16.4 Reasoning Rules

* Local AI is the default.
* Every model output enters `Validating`.
* Invalid output is not `Succeeded`.
* Retry creates a new Model Invocation.
* Frontier escalation preserves the original Reasoning Operation ID.
* Disclosure approval is required when policy defines it.
* Frontier output is validated before success.
* The Reasoning Operation may succeed after earlier model invocations failed.

---

# 17. Model Invocation State Model

## 17.1 Model Invocation States

| State       | Description                              |
| ----------- | ---------------------------------------- |
| `Created`   | Invocation request exists                |
| `Queued`    | Invocation awaits provider capacity      |
| `Starting`  | Provider session is starting             |
| `Streaming` | Provider is returning incremental output |
| `Completed` | Provider returned a complete response    |
| `Failed`    | Provider invocation failed               |
| `Cancelled` | Invocation was cancelled                 |
| `TimedOut`  | Invocation exceeded its deadline         |
| `Rejected`  | Provider or policy rejected the request  |

## 17.2 Model Invocation Rules

* `Completed` means provider transport completed, not that reasoning succeeded.
* Response validation occurs at the Reasoning Operation level.
* A malformed `Completed` response may lead to retry or escalation.
* Provider failure is distinct from invalid model reasoning.
* Token, latency, and usage metadata are preserved.

---

# 18. Escalation State Model

## 18.1 Purpose

The Escalation State Model represents the lifecycle of a Local-to-Frontier reasoning escalation.

The Reasoning Engine owns Escalation state.

## 18.2 Escalation States

| State                 | Category              | Description                                            |
| --------------------- | --------------------- | ------------------------------------------------------ |
| `NotRequired`         | Terminal              | Local reasoning succeeded or escalation is unnecessary |
| `Candidate`           | Initial               | Escalation conditions may be satisfied                 |
| `Evaluating`          | Active                | Escalation policy is being evaluated                   |
| `AwaitingApproval`    | Waiting               | Human approval is required                             |
| `Approved`            | Waiting               | Escalation is authorized but not started               |
| `Rejected`            | Unsuccessful Terminal | Escalation was denied                                  |
| `PreparingDisclosure` | Active                | Context is being filtered for Frontier disclosure      |
| `Ready`               | Waiting               | Disclosure-safe request is ready                       |
| `Running`             | Active                | Frontier model invocation is active                    |
| `Validating`          | Active                | Frontier result is being validated                     |
| `Succeeded`           | Successful Terminal   | Validated Frontier result is available                 |
| `Failed`              | Unsuccessful Terminal | Escalation failed                                      |
| `Cancelled`           | Unsuccessful Terminal | Escalation was cancelled                               |
| `TimedOut`            | Unsuccessful Terminal | Frontier operation timed out                           |
| `Expired`             | Unsuccessful Terminal | Approval or escalation opportunity expired             |

## 18.3 Escalation State Diagram

```text
Candidate
   |
   v
Evaluating
   |
   +--> NotRequired
   |
   +--> AwaitingApproval
   |       |
   |       +--> Approved
   |       +--> Rejected
   |       +--> Expired
   |       +--> Cancelled
   |
   +--> Approved
   |
   +--> Rejected
   |
   +--> Failed

Approved
   |
   v
PreparingDisclosure
   |
   +--> Ready
   |       |
   |       v
   |     Running
   |       |
   |       +--> Validating
   |       |       |
   |       |       +--> Succeeded
   |       |       +--> Failed
   |       |
   |       +--> Failed
   |       +--> TimedOut
   |       +--> Cancelled
   |
   +--> Rejected
   +--> Failed
```

## 18.4 Escalation Transition Table

| Current State         | Trigger                          | Guard                                        | Target State          |
| --------------------- | -------------------------------- | -------------------------------------------- | --------------------- |
| `Candidate`           | Policy evaluation starts         | Local failure or policy trigger exists       | `Evaluating`          |
| `Evaluating`          | Escalation unnecessary           | Local path remains valid                     | `NotRequired`         |
| `Evaluating`          | Approval required                | Disclosure or policy requires Human approval | `AwaitingApproval`    |
| `Evaluating`          | Escalation allowed automatically | Policy permits                               | `Approved`            |
| `Evaluating`          | Escalation forbidden             | Policy prohibits                             | `Rejected`            |
| `Evaluating`          | Evaluation fails                 | Policy cannot be determined                  | `Failed`              |
| `AwaitingApproval`    | Human approves                   | Approval scope valid                         | `Approved`            |
| `AwaitingApproval`    | Human rejects                    | Authorized decision                          | `Rejected`            |
| `AwaitingApproval`    | Approval expires                 | Expiration reached                           | `Expired`             |
| `AwaitingApproval`    | Cancellation requested           | Authorized requester                         | `Cancelled`           |
| `Approved`            | Disclosure preparation starts    | Provider selected                            | `PreparingDisclosure` |
| `PreparingDisclosure` | Context approved and filtered    | Disclosure policy passes                     | `Ready`               |
| `PreparingDisclosure` | Disclosure rejected              | Sensitive context cannot be sent             | `Rejected`            |
| `PreparingDisclosure` | Preparation fails                | Safe context cannot be produced              | `Failed`              |
| `Ready`               | Frontier invocation starts       | Provider available                           | `Running`             |
| `Running`             | Provider returns response        | Transport completed                          | `Validating`          |
| `Running`             | Provider fails                   | Failure permanent or retry exhausted         | `Failed`              |
| `Running`             | Deadline exceeded                | Timeout reached                              | `TimedOut`            |
| `Running`             | Cancellation completes           | Cancellation requested                       | `Cancelled`           |
| `Validating`          | Result valid                     | Required validation passes                   | `Succeeded`           |
| `Validating`          | Result invalid                   | Retry or alternative unavailable             | `Failed`              |

## 18.5 Escalation Guards

Escalation may proceed only when:

* The Task is active
* The Reasoning Operation remains relevant
* Escalation policy permits the provider
* Required approval is valid
* Context disclosure is allowed
* Secrets are removed
* Provider credentials are available
* Cost and rate policy permit invocation
* The escalation has not expired
* Cancellation has not been requested

## 18.6 Escalation Completion Rules

`Succeeded` means:

* Frontier provider returned a response
* Response validation passed
* Required provenance is recorded
* Disclosure record is complete
* Usage metadata is captured
* Result remains linked to the original Reasoning Operation

It does not mean:

* The Task is complete
* The plan is approved
* Code was changed
* A Tool was invoked
* Human review is complete

---

# 19. Memory Capture State Model

## 19.1 Memory Capture States

| State             | Description                                |
| ----------------- | ------------------------------------------ |
| `Created`         | Memory capture request exists              |
| `Classifying`     | Scope and sensitivity are being determined |
| `Redacting`       | Sensitive content is being removed         |
| `Storing`         | Memory is being persisted                  |
| `Stored`          | Memory is available                        |
| `PartiallyStored` | Some optional content was excluded         |
| `Rejected`        | Policy rejected capture                    |
| `Failed`          | Capture failed                             |
| `Expired`         | Memory retention period ended              |
| `Deleted`         | Memory was deleted                         |

## 19.2 Memory Rules

* Memory may expire.
* Deleted or expired Memory is excluded from normal retrieval.
* Memory capture failure does not change authoritative Task or Workflow state.
* Sensitive data may cause `Rejected` or `PartiallyStored`.
* Knowledge promotion uses a separate Knowledge Capture state model.

---

# 20. Knowledge Capture State Model

## 20.1 Knowledge Capture States

| State               | Description                                                 |
| ------------------- | ----------------------------------------------------------- |
| `Candidate`         | Potential Knowledge was identified                          |
| `Validating`        | Provenance, quality, authority, and duplication are checked |
| `AwaitingApproval`  | Human or policy approval is required                        |
| `Approved`          | Capture is authorized                                       |
| `Rejected`          | Capture is rejected                                         |
| `Storing`           | Knowledge entry is being persisted                          |
| `Indexing`          | Knowledge is being indexed                                  |
| `Captured`          | Knowledge is stored and retrievable                         |
| `CapturedUnindexed` | Source is stored but indexing failed                        |
| `Superseded`        | Newer Knowledge replaced this version                       |
| `Failed`            | Capture failed                                              |

## 20.2 Knowledge State Diagram

```text
Candidate
   |
   v
Validating
   |
   +--> AwaitingApproval
   |       |
   |       +--> Approved
   |       +--> Rejected
   |
   +--> Approved
   +--> Rejected
   +--> Failed

Approved
   |
   v
Storing
   |
   +--> Indexing
   |       |
   |       +--> Captured
   |       +--> CapturedUnindexed
   |
   +--> Failed

Captured
   |
   +--> Superseded
```

## 20.3 Knowledge Rules

* Raw model output does not enter `Captured`.
* Provenance is mandatory.
* Human or policy authority must be recorded.
* `CapturedUnindexed` preserves the durable source.
* Superseded Knowledge remains traceable.
* Indexing retry does not create a duplicate Knowledge entry.

---

# 21. Application Lifecycle State Model

## 21.1 Application States

| State                     | Description                                           |
| ------------------------- | ----------------------------------------------------- |
| `Starting`                | Host startup is in progress                           |
| `ValidatingConfiguration` | Required Configuration is being validated             |
| `Initializing`            | Components and Tools are initializing                 |
| `Ready`                   | Application can accept work                           |
| `Running`                 | Application is processing work                        |
| `Degraded`                | Application remains available with reduced capability |
| `Stopping`                | New work is blocked and shutdown is in progress       |
| `Stopped`                 | Application stopped normally                          |
| `Failed`                  | Application cannot operate safely                     |

## 21.2 Application State Diagram

```text
Starting
   |
   v
ValidatingConfiguration
   |
   +--> Initializing
   |       |
   |       +--> Ready
   |       |      |
   |       |      +--> Running
   |       |      |      |
   |       |      |      +--> Degraded
   |       |      |      |       |
   |       |      |      |       +--> Running
   |       |      |      |       +--> Stopping
   |       |      |      |
   |       |      |      +--> Stopping
   |       |      |
   |       |      +--> Stopping
   |       |
   |       +--> Failed
   |
   +--> Failed

Stopping
   |
   +--> Stopped
   +--> Failed
```

## 21.3 Application Rules

* `Ready` means startup validation completed.
* `Running` means work processing is active.
* `Degraded` indicates one or more optional capabilities are unavailable.
* Critical Configuration, Event Bus, persistence, or security failure may cause `Failed`.
* During `Stopping`, new Tasks or Workflows are rejected or deferred.
* Durable Workflow state is persisted before process exit where possible.

---

# 22. Cross-Entity State Relationships

## 22.1 Task and Workflow

A Task may own or reference multiple Workflows.

Typical relationship:

```text
Task: InProgress
    |
    +--> Workflow A: Completed
    +--> Workflow B: Running
    +--> Workflow C: Created
```

Task state is not a direct copy of Workflow state.

Examples:

* A Task may remain `InProgress` after one Workflow completes.
* A Workflow may fail while the Task enters `Blocked` rather than `Failed`.
* A replacement Workflow may recover a failed Task path.
* A Task enters `Completed` only after acceptance criteria are satisfied.

## 22.2 Workflow and Workflow Step

A Workflow state is derived through Workflow policy, not simple counting.

Examples:

* One optional Step may fail while Workflow completes.
* One required Step failure may move Workflow to `Recovering`.
* Active Steps prevent Workflow completion.
* A pending approval moves Workflow to `AwaitingApproval`.

## 22.3 Workflow Step and Execution

A Workflow Step may have multiple Executions only when recovery, retry restructuring, or implementation policy permits.

Typical relationship:

```text
Workflow Step: Running
    |
    +--> Execution: Running
```

After a retry:

```text
Workflow Step: Running
    |
    +--> Execution
            |
            +--> Attempt 1: Failed
            +--> Attempt 2: Running
```

## 22.4 Execution and Tool Invocation

An Execution may invoke one or more Tools according to the Step definition.

A single Tool Invocation failure does not automatically determine the final Execution state.

The Execution Engine classifies and applies retry or recovery policy.

## 22.5 Reasoning and Escalation

A Reasoning Operation may contain:

* Multiple Local Model Invocations
* Zero or one active Escalation
* One or more Frontier Model Invocations if provider retry policy permits

Escalation success returns control to the Reasoning Operation for final validation and result construction.

---

# 23. State Consistency Rules

## 23.1 Parent Cannot Complete with Required Active Children

Examples:

* Task cannot complete while a required Workflow is active.
* Workflow cannot complete while a required Step is active.
* Execution cannot succeed while an active Tool Invocation remains unresolved.
* Reasoning cannot succeed while result validation is incomplete.

## 23.2 Parent Cancellation Propagates Downward

Task cancellation requests cancellation of active Workflows.

Workflow cancellation requests cancellation of active Executions.

Execution cancellation requests cancellation of active Tool Invocations.

Propagation may be asynchronous.

## 23.3 Child Failure Propagates Upward Through Policy

A child failure is reported upward.

The parent owner determines whether to:

* Retry
* Recover
* Replan
* Block
* Fail
* Request Human review
* Ignore an optional failure

## 23.4 Terminal Child State Is Immutable

A terminal Attempt or Tool Invocation result is not rewritten.

A new retry creates a new Attempt or Invocation.

## 23.5 State and Event Consistency

A state-change event is published only after the owning component accepts the transition.

Where durability is required, publication occurs after or atomically with persistence according to the delivery design.

## 23.6 State and External Side Effects

State does not claim an external side effect succeeded without confirmation.

Examples:

* Git commit requires a commit hash.
* Git push requires remote confirmation.
* File save requires successful write confirmation.
* Build requires a successful process result and required artifacts.
* Knowledge capture requires durable storage confirmation.

---

# 24. Retry State Rules

## 24.1 Retry Eligibility

Retry requires:

* Classified failure
* Applicable retry policy
* Remaining attempt budget
* Valid parent state
* No cancellation request
* Retry-safe operation
* Required resources available or expected to recover

## 24.2 Retry State Pattern

```text
Running
   |
   | Retryable Failure
   v
WaitingForRetry
   |
   | Delay and guards satisfied
   v
Preparing or Scheduled
   |
   v
Running
```

## 24.3 Retry Invariants

* Attempt count increases.
* Previous result remains immutable.
* Retry reason is recorded.
* Input changes are recorded.
* Retry does not change Human approval scope unless material behavior changes.
* A materially changed operation may require replanning rather than retry.

## 24.4 Retry Exhaustion

When retry is exhausted, the owner transitions to:

* `Failed`
* `EvaluatingEscalation`
* `Recovering`
* `Replanning`
* `AwaitingApproval`
* `Blocked`

The target depends on the owning state model and policy.

---

# 25. Cancellation State Rules

## 25.1 Cancellation Request

A cancellation request does not immediately imply terminal `Cancelled`.

The owner first transitions to a cancelling state where applicable.

```text
Running
   |
   | Cancellation Requested
   v
Cancelling
   |
   +--> Cancelled
   +--> Failed
   +--> Unknown
```

## 25.2 Cancellation Invariants

* Cancellation requester is recorded.
* Cancellation reason is recorded.
* New child work is not started.
* Active operations receive cancellation signals.
* Completed work is preserved.
* Partial external side effects are reported.
* Cancellation does not erase failure history.
* Cancellation may require compensation.

---

# 26. Timeout State Rules

## 26.1 Timeout Trigger

Timeout occurs when an operation exceeds its configured deadline.

## 26.2 Timeout Handling

```text
Running
   |
   | Deadline Exceeded
   v
TimedOut
   |
   +--> Parent Recovery
   +--> Parent Retry
   +--> Parent Failure
   +--> Human Review
```

A Tool Invocation may enter `Cancelling` before final `TimedOut` classification if the Tool requires termination handling.

## 26.3 Timeout Invariants

* Deadline is recorded.
* Elapsed time is recorded.
* Cancellation attempt is recorded.
* External side-effect uncertainty is recorded.
* Timeout retry requires safety analysis.
* Timeout is not silently converted into normal cancellation.

---

# 27. Failure State Rules

## 27.1 Failure Record

A failure transition must include:

* Error category
* Error code
* Human-readable message
* Technical diagnostic
* Retry eligibility
* Recovery eligibility
* Related component
* External system where applicable
* Attempt number
* Correlation identifiers
* Sensitive-data redaction status

## 27.2 Failure Does Not Erase Previous Success

If a later Step fails, previously successful Steps remain successful.

If compensation reverses an effect, both the original success and compensation result remain recorded.

## 27.3 Unknown State

When external final state is uncertain:

* Do not claim success.
* Do not automatically retry a non-idempotent operation.
* Inspect external state where possible.
* Request Human review when uncertainty remains.
* Preserve all diagnostic evidence.

---

# 28. Pause and Suspension Rules

## 28.1 Pause

Pause is intentional and controlled.

Typical triggers:

* Human requests pause
* Workflow schedule window closes
* Resource policy requires temporary pause

Pause assumes resumption is expected.

## 28.2 Suspension

Suspension protects recoverability.

Typical triggers:

* Process shutdown
* External state uncertainty
* Persistence outage
* Tool disconnection
* Unsafe runtime condition
* Required manual intervention

Suspension may require recovery before resumption.

---

# 29. Replanning State Rules

Replanning occurs when the current Execution Plan is no longer valid or sufficient.

Triggers include:

* Required Tool unavailable
* External state changed
* Repeated execution failure
* Invalid assumption
* New Human constraint
* Security policy change
* Frontier reasoning result
* Acceptance criteria change

Replanning rules:

* Previous plan is retained.
* New plan receives a new version.
* Material changes require new approval.
* Current Workflow may resume only if the new plan is compatible.
* Otherwise a replacement Workflow may be created.

---

# 30. Persistence Requirements

## 30.1 Durable State

The following state should be durable:

* Task state
* Execution Plan version and approval state
* Workflow state
* Workflow Step state
* Execution result and attempt history
* Escalation state and disclosure record
* Knowledge capture state
* Approval state
* Critical Tool Invocation results
* Audit records

## 30.2 Recoverable Runtime State

The following state should be recoverable where practical:

* Active Workflow scheduling position
* Pending retries
* Active approval waits
* Tool health
* Context Package references
* Reasoning attempt history
* Cancellation intent
* Suspension reason

## 30.3 Ephemeral State

The following may remain ephemeral unless policy requires otherwise:

* Streaming token buffers
* Temporary progress snapshots
* In-memory caches
* Noncritical Tool health samples
* Temporary file handles
* Transient telemetry buffers

## 30.4 Persistence Timing

State should be persisted:

* Before externally visible irreversible actions where required
* Before publishing durable state-change events
* Before entering long waiting states
* Before application shutdown
* After confirmed external side effects
* After terminal transitions

---

# 31. Concurrency Rules

## 31.1 Optimistic Concurrency

State updates should detect whether another operation changed the entity after it was read.

## 31.2 Duplicate Commands

Duplicate Commands must not create unintended duplicate side effects.

Examples requiring protection:

* Start Workflow
* Execute Step
* Commit Git changes
* Push remote branch
* Capture Knowledge
* Approve plan

## 31.3 Concurrent State Changes

When conflicting transitions occur:

* The owner validates the current state.
* One valid transition succeeds.
* Conflicting transitions are rejected or retried using fresh state.
* The losing operation receives an explicit conflict result.

## 31.4 Cancellation Races

If success and cancellation occur concurrently:

* The owner determines which transition was confirmed first.
* Confirmed external success is not rewritten as cancelled.
* Cancellation intent remains in history.
* Parent components receive the final classified result.

---

# 32. Event Mapping

Typical state-change events include:

| Entity            | Transition                | Event                                  |
| ----------------- | ------------------------- | -------------------------------------- |
| Task              | Any to `Ready`            | `TaskReady`                            |
| Task              | Any to `InProgress`       | `TaskStarted`                          |
| Task              | Any to `Blocked`          | `TaskBlocked`                          |
| Task              | Any to `Completed`        | `TaskCompleted`                        |
| Task              | Any to `Failed`           | `TaskFailed`                           |
| Workflow          | Any to `Running`          | `WorkflowStarted` or `WorkflowResumed` |
| Workflow          | Any to `Paused`           | `WorkflowPaused`                       |
| Workflow          | Any to `Recovering`       | `WorkflowRecoveryStarted`              |
| Workflow          | Any to `Completed`        | `WorkflowCompleted`                    |
| Execution         | Any to `Running`          | `ExecutionStarted`                     |
| Execution         | Any to `WaitingForRetry`  | `ExecutionRetryScheduled`              |
| Execution         | Any to `Succeeded`        | `ExecutionCompleted`                   |
| Execution         | Any to `Failed`           | `ExecutionFailed`                      |
| Tool Invocation   | Any to `Running`          | `ToolInvocationStarted`                |
| Tool Invocation   | Any to `Succeeded`        | `ToolInvocationCompleted`              |
| Tool Invocation   | Any to `Failed`           | `ToolInvocationFailed`                 |
| Escalation        | Any to `AwaitingApproval` | `EscalationApprovalRequested`          |
| Escalation        | Any to `Running`          | `EscalationStarted`                    |
| Escalation        | Any to `Succeeded`        | `EscalationCompleted`                  |
| Knowledge Capture | Any to `Captured`         | `KnowledgeCaptured`                    |

Exact Event definitions belong to `0370-EventModel.md`.

---

# 33. State Security Rules

1. State changes require authorization where applicable.
2. Human approval state must include approver identity.
3. State history is audit-sensitive.
4. Secrets must not appear in transition reasons or metadata.
5. Frontier disclosure state must preserve the approved disclosure scope.
6. Tool Invocation state must preserve authorization context.
7. State inspection respects project and user boundaries.
8. State transitions cannot bypass policy through model output.
9. Knowledge capture state requires provenance.
10. Deleted Memory must not be returned by normal state queries.
11. Protected branch operations require explicit authority.
12. State repair operations must be auditable.

---

# 34. State Observability Rules

Every active entity should expose:

* Current state
* State-entered timestamp
* Current attempt
* Waiting reason
* Blocking dependency
* Required approval
* Cancellation status
* Timeout deadline
* Last failure
* Recovery status
* Correlation identifiers

Terminal entities should expose:

* Final state
* Completion timestamp
* Outcome
* Attempt history
* Failure or cancellation reason
* Related artifacts
* Human review status
* Audit references

---

# 35. State Performance Rules

* State queries must be efficient.
* Large state histories must support pagination.
* High-frequency progress updates should not produce excessive durable state writes.
* Terminal transitions must not be delayed by noncritical telemetry.
* Retry scheduling should avoid busy waiting.
* Workflow scheduling must use bounded scans.
* State persistence should support incremental updates.
* State caches must detect stale versions.
* Long-running operations must not hold global state locks.

---

# 36. State Invariants

The following invariants are mandatory.

1. One component owns each entity state.
2. Invalid transitions are rejected.
3. Terminal attempt records are immutable.
4. Retry creates a new attempt.
5. Cancellation is distinct from failure.
6. Timeout is distinct from cancellation.
7. Rejection is distinct from failure.
8. A parent does not complete while required children remain active.
9. A Tool Invocation cannot succeed without validated Tool output.
10. An Execution cannot succeed while its required Tool Invocation is unresolved.
11. A Workflow cannot complete while required Steps remain incomplete.
12. A Task cannot complete before acceptance criteria are satisfied.
13. A Reasoning Operation cannot succeed before output validation.
14. Frontier escalation cannot run before required approval and disclosure filtering.
15. Knowledge cannot be captured without provenance.
16. External success is not inferred without confirmation.
17. Unknown external state is not treated as success.
18. State history is preserved.
19. Human authority remains final.
20. Documentation is authoritative.

---

# 37. Example End-to-End State Progression

## 37.1 Successful Code Change

```text
Task
Created -> Ready -> InProgress -> Completed

Context Preparation
Created -> Retrieving -> Filtering -> Validating -> Prepared

Reasoning Operation
Created -> Preparing -> RunningLocal -> Validating -> Succeeded

Execution Plan
Draft -> Validating -> AwaitingApproval -> Approved -> Consumed

Workflow
Created -> Ready -> Running -> Completed

Workflow Steps
Pending -> Ready -> Scheduled -> Running -> Succeeded

Executions
Created -> Queued -> Preparing -> Running -> Succeeded

Tool Invocations
Created -> Validating -> Queued -> Starting -> Running -> Succeeded
```

## 37.2 Build Failure with Recovery

```text
Task
InProgress

Workflow
Running -> Recovering -> Running -> Completed

Build Step
Running -> WaitingForRetry -> Scheduled -> Running -> Succeeded

Execution
Running -> WaitingForRetry -> Preparing -> Running -> Succeeded

Attempt 1
Running -> Failed

Attempt 2
Running -> Succeeded
```

## 37.3 Local Failure with Frontier Escalation

```text
Reasoning Operation
RunningLocal
    -> Validating
    -> WaitingForRetry
    -> RunningLocal
    -> Validating
    -> EvaluatingEscalation
    -> AwaitingEscalationApproval
    -> RunningFrontier
    -> Validating
    -> Succeeded

Escalation
Candidate
    -> Evaluating
    -> AwaitingApproval
    -> Approved
    -> PreparingDisclosure
    -> Ready
    -> Running
    -> Validating
    -> Succeeded
```

## 37.4 Git Push with Unknown External Result

```text
Tool Invocation
Running -> Cancelling -> Unknown

Execution
Running -> Failed

Workflow
Running -> Suspended

Task
InProgress -> Blocked
```

The system must inspect the remote repository before retrying.

## 37.5 Human Cancellation

```text
Task
InProgress -> Cancelled

Workflow
Running -> Cancelling -> Cancelled

Execution
Running -> Cancelling -> Cancelled

Tool Invocation
Running -> Cancelling -> Cancelled
```

---

# 38. Out of Scope

This State Model does not define:

* Concrete C# enums
* Class inheritance
* Database table design
* Event transport
* State machine library selection
* User interface colors or labels
* Exact retry delays
* Exact timeout durations
* Exact escalation attempt count
* Tool-specific internal state
* External system state machines
* Distributed transaction implementation

These concerns are defined in later documents where required.

---

# 39. Traceability

## 39.1 Derived From

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`

## 39.2 Referenced By

* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* Future Specification documents
* Future API documents
* Implementation projects

---

# 40. References

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
