# 0420-WorkflowSpecification.md

---

# Document Metadata

| Field                 | Value                                                                                                                                                                                                                        |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document              | Workflow Specification                                                                                                                                                                                                       |
| Document ID           | SPEC-0420                                                                                                                                                                                                                    |
| Version               | 1.0.0                                                                                                                                                                                                                        |
| Status                | Draft                                                                                                                                                                                                                        |
| Owner                 | Agent09 Specification Team                                                                                                                                                                                                   |
| Primary Domain Source | `docs/03-Domain/0320-WorkflowModel.md`                                                                                                                                                                                       |
| Depends On            | `AGENTS.md`, `Agent09_Custom_GPT_Handoff.md`, `docs/04-Specification/0400-SpecificationOverview.md`, `docs/04-Specification/0410-TaskSpecification.md`, Architecture documents `0210`–`0290`, Domain documents `0300`–`0370` |
| Last Updated          | 2026-07-29                                                                                                                                                                                                                   |

---

# 1. Purpose

This document defines implementation-ready behavioral contracts for the Agent09 Workflow Domain.

It specifies:

* Workflow Aggregate behavior
* Workflow Step behavior
* Workflow Application Service behavior
* Workflow creation
* Workflow validation
* Workflow readiness
* dependency evaluation
* scheduling
* Step readiness
* Step queueing
* dispatch coordination
* Execution attachment
* Step result observation
* verification
* retry
* recovery
* replanning
* approval waiting
* input waiting
* blocking
* suspension
* cancellation
* completion
* failure
* reopening
* archival
* optimistic concurrency
* idempotency
* persistence
* outbox behavior
* authorization
* classification
* audit
* observability
* errors
* acceptance criteria
* testing

This Specification translates `0320-WorkflowModel.md` into contracts that can be implemented without redefining Workflow Domain meaning.

---

# 2. Scope

This document covers:

* Workflow Aggregate
* Workflow Step Entity
* Workflow lifecycle
* Workflow Step lifecycle
* dependency graph
* scheduling eligibility
* concurrency limits
* Step dispatch
* Execution references
* retry policy observation
* cancellation propagation
* result verification
* Workflow completion
* Workflow replanning
* Workflow recovery
* Workflow Events
* Workflow queries
* Workflow Repository Port
* Workflow policies
* Workflow read models
* Workflow security
* Workflow persistence
* Workflow acceptance tests

---

# 3. Non-Goals

This document does not define:

* Tool Invocation implementation
* model-provider implementation
* remote worker implementation
* Context Package construction
* Plan generation algorithm
* concrete queue technology
* concrete scheduler technology
* database schema
* ORM mapping
* API endpoint paths
* JSON property names
* exact timeout values
* exact retry counts
* exact parallelism values
* exact worker protocol
* UI layout
* deployment topology

These belong to Execution, Tool, Agent, API, Development, Deployment, Configuration, Security, or ADR documents.

---

# 4. Upstream Traceability

## 4.1 Primary Domain Source

* `docs/03-Domain/0320-WorkflowModel.md`

## 4.2 Related Domain Sources

* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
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

---

# 5. Workflow Definition

A Workflow represents a governed, executable coordination plan for achieving a Task outcome.

A Workflow defines:

* ordered and dependency-constrained Steps
* readiness rules
* scheduling rules
* execution coordination
* approval and input gates
* retry behavior
* recovery behavior
* completion behavior
* cancellation behavior
* Human authority boundaries

A Workflow does not:

* execute Tools directly
* invoke model providers directly
* own Tool Invocation state
* own Execution Attempt details
* grant approval
* infer authority from Events
* mutate Task state directly
* publish Knowledge directly

---

# 6. Workflow Aggregate

The Workflow Aggregate is the authoritative owner of Workflow coordination state.

The Workflow Aggregate MUST own:

* Workflow ID
* Task ID
* Task version used for planning
* Plan ID where applicable
* Workflow state
* Workflow version
* Step collection
* dependency graph
* scheduling policy reference
* concurrency policy reference
* retry policy reference
* approval requirements
* input requirements
* blocking state
* suspension state
* cancellation intent
* completion summary
* failure summary
* replanning history
* transition history
* correlation references

The Workflow Aggregate MUST NOT own:

* Task Aggregate fields
* Tool Registration state
* Tool Invocation state
* Execution Attempt internals
* Knowledge Entry authority
* secret values
* provider SDK objects

---

# 7. Workflow Step Entity

A Workflow Step is an Entity owned by one Workflow Aggregate.

A Workflow Step MUST have:

* Step ID
* stable position or logical ordering information
* title
* purpose
* Step type
* state
* dependencies
* required inputs
* expected outputs
* acceptance conditions
* execution policy
* retry policy reference
* timeout policy reference
* approval requirement
* classification
* Execution references
* result references
* failure information
* version or revision information
* transition history where required

A Step MUST NOT exist independently of its owning Workflow.

---

# 8. Workflow Identity Contract

Every Workflow MUST have a stable Workflow ID.

The Workflow ID:

* MUST be immutable
* MUST be unique
* MUST remain stable across suspension
* MUST remain stable across recovery
* MUST remain stable across replanning revisions
* MUST remain distinct from Task ID
* MUST remain distinct from Plan ID
* MUST remain distinct from Execution ID

---

# 9. Workflow Version Contract

The Workflow Aggregate MUST use optimistic concurrency.

Every successful mutation MUST increment Workflow version.

A modifying command MUST include:

* Workflow ID
* expected Workflow version
* command identity or idempotency key where retryable

A version mismatch MUST return `WorkflowVersionConflict`.

The implementation MUST NOT silently overwrite newer Workflow state.

---

# 10. Workflow States

The baseline Workflow states are:

* Draft
* Validating
* Ready
* Running
* AwaitingInput
* AwaitingApproval
* Blocked
* Suspended
* Replanning
* Cancelling
* Cancelled
* Failed
* Completed
* Archived

State names MUST preserve the meaning defined in `0320-WorkflowModel.md`.

---

# 11. Workflow Step States

The baseline Step states are:

* Pending
* Ready
* Queued
* Dispatching
* Running
* AwaitingInput
* AwaitingApproval
* Blocked
* Suspended
* Verifying
* RetryPending
* Recovering
* Cancelling
* Cancelled
* Failed
* Completed
* Skipped

---

# 12. Terminal Workflow States

The following Workflow states are terminal for ordinary processing:

* Cancelled
* Failed
* Completed
* Archived

A terminal Workflow MUST NOT accept ordinary scheduling or dispatch commands.

Explicit recovery, archival, restoration, or governed correction MAY be permitted by policy.

---

# 13. Terminal Step States

The following Step states are terminal within a Workflow revision:

* Cancelled
* Failed
* Completed
* Skipped

A Step MAY be superseded by replanning, but its prior terminal history MUST remain immutable.

---

# 14. Workflow Application Service

The Workflow Application Service coordinates Workflow use cases.

It MUST:

1. identify and authorize the caller
2. validate request structure
3. load Workflow Aggregate state
4. load policy inputs
5. invoke Domain operations
6. persist Workflow state using optimistic concurrency
7. persist Domain Events through the outbox
8. coordinate Execution commands through Ports
9. coordinate approval and input observations
10. record required audit evidence
11. normalize errors
12. preserve correlation and causation

It MUST NOT:

* mutate Workflow fields directly
* execute Steps itself
* invoke Tools directly
* bypass approval
* silently retry unsafe external operations
* overwrite concurrent state
* treat Event delivery as authority
* expose provider-specific types

---

# 15. CreateWorkflow Command Contract

## 15.1 Requirement ID

`SPEC-0420-CMD-001`

## 15.2 Purpose

Creates a Workflow in Draft from an approved planning result or authorized manual definition.

## 15.3 Required Inputs

* Workflow ID or identity creation request
* Task ID
* Task version
* Workflow title
* Step definitions
* dependency definitions
* classification
* creator identity
* idempotency key
* correlation ID

## 15.4 Optional Inputs

* Plan ID
* planning operation ID
* scheduling policy reference
* retry policy reference
* concurrency policy reference
* approval requirements
* metadata
* external references

## 15.5 Preconditions

* caller is authorized
* Task exists
* Task state is eligible
* Task version matches the planning basis
* Step identities are unique
* dependency graph is valid
* classification is valid
* secret values are absent
* idempotency key is valid

## 15.6 Postconditions

* Workflow exists in Draft
* all Steps exist in Pending
* dependency graph is stored
* Workflow version is initialized
* `WorkflowCreated` is emitted
* outbox record is persisted atomically

---

# 16. AddWorkflowStep Command Contract

## 16.1 Requirement ID

`SPEC-0420-CMD-002`

Adding a Step MUST define:

* Step ID
* title
* purpose
* Step type
* expected output
* acceptance condition
* classification
* dependencies
* execution policy
* retry policy
* timeout policy
* approval requirement where applicable

The command MUST reject:

* duplicate Step ID
* invalid dependency
* self-dependency
* dependency cycle
* unsupported classification
* illegal Workflow state

---

# 17. UpdateWorkflowStep Command Contract

## 17.1 Requirement ID

`SPEC-0420-CMD-003`

A Step update MUST:

* identify the Step
* include expected Workflow version
* preserve prior revision
* record reason
* validate dependency graph
* re-evaluate readiness
* re-evaluate scheduling
* emit `WorkflowStepUpdated`

A Running Step MUST NOT be materially rewritten.

Material change to a Running Step requires cancellation, recovery, or replanning.

---

# 18. RemoveWorkflowStep Command Contract

## 18.1 Requirement ID

`SPEC-0420-CMD-004`

A Step MAY be removed only when:

* Workflow state permits
* Step is not Running
* Step has no protected execution history
* dependent Steps remain valid
* actor is authorized

Removal MUST preserve history when the Step was previously scheduled or executed.

---

# 19. AddWorkflowDependency Command Contract

## 19.1 Requirement ID

`SPEC-0420-CMD-005`

A dependency command MUST define:

* predecessor Step ID
* successor Step ID
* dependency type
* completion condition
* reason

The command MUST reject:

* self-dependency
* duplicate dependency
* missing Step
* graph cycle
* classification violation
* invalid dependency condition

---

# 20. RemoveWorkflowDependency Command Contract

## 20.1 Requirement ID

`SPEC-0420-CMD-006`

Dependency removal MUST:

* preserve prior graph history
* re-evaluate successor readiness
* re-evaluate Workflow validity
* reject removal required by policy
* emit `WorkflowDependencyRemoved`

---

# 21. ValidateWorkflow Command Contract

## 21.1 Requirement ID

`SPEC-0420-CMD-007`

Validation MUST evaluate:

* Workflow identity
* Task reference
* Task version
* Step uniqueness
* dependency graph
* cycle absence
* Step inputs
* Step outputs
* acceptance conditions
* classification
* execution policy
* retry policy
* timeout policy
* approval requirements
* concurrency policy
* required terminal path

Possible decisions:

* Valid
* MissingStep
* DuplicateStep
* InvalidDependency
* DependencyCycle
* MissingAcceptanceCondition
* MissingExecutionPolicy
* InvalidClassification
* TaskVersionStale
* ApprovalConfigurationInvalid
* RetryPolicyInvalid
* TimeoutPolicyInvalid
* InvalidTerminalPath

---

# 22. MarkWorkflowReady Command Contract

## 22.1 Requirement ID

`SPEC-0420-CMD-008`

## 22.2 Preconditions

* Workflow is Draft or Replanning
* validation succeeded
* Task version remains valid
* required approval prerequisites are satisfied
* no unresolved critical block exists
* expected Workflow version matches

## 22.3 Postconditions

* Workflow state becomes Ready
* initial eligible Steps become Ready
* validation evidence is stored
* `WorkflowMarkedReady` is emitted

---

# 23. StartWorkflow Command Contract

## 23.1 Requirement ID

`SPEC-0420-CMD-009`

## 23.2 Preconditions

* Workflow is Ready
* expected version matches
* caller is authorized
* Task remains eligible
* cancellation is absent
* required approval is valid
* scheduling capacity is available or queueing is permitted

## 23.3 Postconditions

* Workflow state becomes Running
* scheduling cycle begins
* eligible Steps remain or become Ready
* `WorkflowStarted` is emitted

Starting a Workflow MUST NOT directly start Tool Invocation.

---

# 24. EvaluateWorkflowScheduling Command Contract

## 24.1 Requirement ID

`SPEC-0420-CMD-010`

Scheduling evaluation MUST inspect:

* Workflow state
* Step states
* dependency completion
* dependency conditions
* classification
* approval
* input availability
* concurrency limit
* resource observations
* cancellation
* suspension
* retry timing
* external unknown state

The evaluation MUST produce deterministic reason codes.

---

# 25. MarkStepReady Command Contract

## 25.1 Requirement ID

`SPEC-0420-CMD-011`

A Step MAY become Ready only when:

* all mandatory dependencies are satisfied
* required inputs exist
* required approval is valid
* Workflow is Running or otherwise scheduling-eligible
* Step is Pending, RetryPending, Recovering, or an eligible waiting state
* cancellation is absent
* classification rules are satisfied
* concurrency policy does not prohibit readiness

## 25.2 Event

* `WorkflowStepReady`

---

# 26. QueueWorkflowStep Command Contract

## 26.1 Requirement ID

`SPEC-0420-CMD-012`

## 26.2 Required Inputs

* Workflow ID
* Step ID
* expected Workflow version
* dispatch request ID
* execution request definition
* idempotency key
* correlation ID

## 26.3 Preconditions

* Step is Ready
* Workflow is Running
* capacity policy allows queueing
* approval remains valid
* required inputs remain current
* Task and Workflow revisions remain compatible

## 26.4 Postconditions

* Step state becomes Queued
* dispatch request reference is stored
* `WorkflowStepQueued` is emitted

Queueing does not prove Execution creation.

---

# 27. BeginStepDispatch Command Contract

## 27.1 Requirement ID

`SPEC-0420-CMD-013`

Dispatch begins only when:

* Step is Queued
* dispatcher lease or ownership is valid
* duplicate dispatch is prevented
* cancellation is absent
* expected Workflow version matches

The Step state becomes Dispatching.

`WorkflowStepDispatchStarted` is emitted.

---

# 28. AttachExecution Command Contract

## 28.1 Requirement ID

`SPEC-0420-CMD-014`

## 28.2 Purpose

Associates a created Execution with a Workflow Step.

## 28.3 Required Inputs

* Workflow ID
* Step ID
* Execution ID
* Execution Attempt reference
* execution request ID
* observed Execution state
* expected Workflow version

## 28.4 Preconditions

* Step is Queued or Dispatching
* execution request identity matches
* Execution belongs to the Step
* duplicate attachment is consistent
* classification matches or is more restrictive

## 28.5 Postconditions

* Execution reference is stored
* Step state becomes Running when execution started
* `ExecutionAttachedToWorkflowStep` is emitted

---

# 29. RecordStepExecutionStarted Command Contract

## 29.1 Requirement ID

`SPEC-0420-CMD-015`

The command MUST validate:

* Execution ID
* Step ID
* Workflow ID
* execution request ID
* current Execution Attempt
* Event schema
* classification
* duplicate delivery

A valid observation transitions the Step to Running.

---

# 30. RecordStepProgress Command Contract

## 30.1 Requirement ID

`SPEC-0420-CMD-016`

Progress observations MAY include:

* normalized progress state
* percentage where meaningful
* phase
* heartbeat
* Artifact reference
* warning
* estimated remaining observation

Progress MUST NOT be treated as authoritative completion.

Progress Events SHOULD be bounded and minimized.

---

# 31. RecordStepExecutionSucceeded Command Contract

## 31.1 Requirement ID

`SPEC-0420-CMD-017`

## 31.1 Preconditions

* Execution reference matches
* result belongs to current Attempt
* result schema is valid
* classification is valid
* no conflicting terminal observation exists

## 31.2 Postconditions

* Step enters Verifying
* result references are stored
* `WorkflowStepExecutionSucceeded` is emitted

Execution success does not automatically imply Step completion.

---

# 32. VerifyWorkflowStep Command Contract

## 32.1 Requirement ID

`SPEC-0420-CMD-018`

Verification MUST evaluate:

* expected output
* actual result
* acceptance conditions
* evidence
* classification
* security policy
* stale result
* Step revision
* Task revision where relevant
* Human acceptance requirement
* unknown external state

Possible decisions:

* Accepted
* Rejected
* AdditionalEvidenceRequired
* HumanReviewRequired
* StaleResult
* ClassificationViolation
* UnknownExternalState
* RetryRecommended
* ReplanRecommended

---

# 33. CompleteWorkflowStep Command Contract

## 33.1 Requirement ID

`SPEC-0420-CMD-019`

## 33.2 Preconditions

* Step is Verifying
* verification decision is Accepted
* required evidence is stored
* required Human approval exists
* no unresolved critical uncertainty exists
* expected Workflow version matches

## 33.3 Postconditions

* Step becomes Completed
* completion evidence is stored
* dependent Steps are re-evaluated
* Workflow completion is re-evaluated
* `WorkflowStepCompleted` is emitted

---

# 34. RejectWorkflowStepResult Command Contract

## 34.1 Requirement ID

`SPEC-0420-CMD-020`

A rejected result MUST record:

* rejection reason
* acceptance condition failures
* evidence
* verifier identity
* retry recommendation
* replanning recommendation
* classification

The Step MAY become:

* RetryPending
* Blocked
* Failed
* Replanning candidate
* AwaitingInput
* AwaitingApproval

---

# 35. RecordStepExecutionFailed Command Contract

## 35.1 Requirement ID

`SPEC-0420-CMD-021`

The failure observation MUST include:

* Execution ID
* Attempt ID
* normalized failure category
* retryability observation
* external-state certainty
* evidence reference
* occurred timestamp

The Workflow MUST apply retry or recovery policy before terminally failing the Step.

---

# 36. ScheduleStepRetry Command Contract

## 36.1 Requirement ID

`SPEC-0420-CMD-022`

Retry scheduling MUST define:

* prior Execution Attempt
* failure category
* retry policy version
* retry eligibility
* delay observation
* next eligible time
* idempotency scope
* approval implications
* classification implications

A retry MUST create a new Execution Attempt.

Prior Attempt history MUST remain immutable.

---

# 37. MarkStepRetryPending Command Contract

## 37.1 Requirement ID

`SPEC-0420-CMD-023`

The Step becomes RetryPending when:

* retry is permitted
* cancellation is absent
* retry limit is not exhausted
* external state is sufficiently known
* required approval remains valid
* next retry time is recorded

---

# 38. BeginStepRecovery Command Contract

## 38.1 Requirement ID

`SPEC-0420-CMD-024`

Recovery begins when:

* Step result is uncertain
* external state is unknown
* Execution recovery is required
* prior dispatcher state is unavailable
* partial side effects may exist

The Step becomes Recovering.

`WorkflowStepRecoveryStarted` is emitted.

---

# 39. CompleteStepRecovery Command Contract

## 39.1 Requirement ID

`SPEC-0420-CMD-025`

Recovery outcomes include:

* ExecutionRecoveredRunning
* ResultRecoveredSucceeded
* ResultRecoveredFailed
* SafeToRetry
* CompensationRequired
* HumanReviewRequired
* UnknownStatePersists

The resulting Step transition MUST follow policy.

---

# 40. MarkStepAwaitingInput Command Contract

## 40.1 Requirement ID

`SPEC-0420-CMD-026`

An input requirement MUST define:

* requirement ID
* requested information
* reason
* source
* required actor
* blocking status
* classification
* expiration observation

The Step becomes AwaitingInput.

---

# 41. RecordWorkflowInput Command Contract

## 41.1 Requirement ID

`SPEC-0420-CMD-027`

Input recording MUST:

* identify the requirement
* preserve source
* preserve classification
* validate the input
* exclude secret values
* resolve the requirement when valid
* re-evaluate Step readiness
* emit `WorkflowInputRecorded`

---

# 42. MarkStepAwaitingApproval Command Contract

## 42.1 Requirement ID

`SPEC-0420-CMD-028`

Approval waiting MUST identify:

* protected operation
* Step
* approval purpose
* requested scope
* provider or capability where applicable
* classification
* expiration
* approver role

The Step stores an approval reference requirement, not approval authority.

---

# 43. RecordWorkflowApprovalObservation Command Contract

## 43.1 Requirement ID

`SPEC-0420-CMD-029`

Approval validation MUST consider:

* Approval ID
* target Workflow and Step
* operation
* scope
* provider
* classification
* expiration
* revocation
* version binding
* maximum uses
* prior usage

An approval Event alone MUST NOT grant authority.

---

# 44. BlockWorkflowStep Command Contract

## 44.1 Requirement ID

`SPEC-0420-CMD-030`

A Step block MUST define:

* block ID
* category
* reason
* source
* severity
* evidence
* resolution requirement
* blocking status

The Step becomes Blocked.

The Workflow MAY also become Blocked depending on policy.

---

# 45. UnblockWorkflowStep Command Contract

## 45.1 Requirement ID

`SPEC-0420-CMD-031`

Unblocking MUST:

* verify block resolution
* validate evidence
* preserve history
* re-evaluate dependencies
* re-evaluate approval
* re-evaluate inputs
* re-evaluate scheduling

The Step does not automatically become Running.

---

# 46. BlockWorkflow Command Contract

## 46.1 Requirement ID

`SPEC-0420-CMD-032`

A Workflow MAY become Blocked when:

* no progress is possible
* a critical dependency is unresolved
* required approval is unavailable
* required input is unavailable
* external state is unknown
* security policy prevents continuation
* a required subsystem is unavailable
* Human decision is required

---

# 47. UnblockWorkflow Command Contract

## 47.1 Requirement ID

`SPEC-0420-CMD-033`

A Workflow may be unblocked only when:

* critical block is resolved
* policy permits continuation
* cancellation is absent
* required approval is valid
* Step states are re-evaluated
* expected Workflow version matches

---

# 48. SuspendWorkflow Command Contract

## 48.1 Requirement ID

`SPEC-0420-CMD-034`

Suspension MUST record:

* reason
* actor
* prior state
* active Steps
* active Executions
* cancellation policy observation
* expected resume conditions

Suspension MUST NOT imply automatic Execution cancellation.

---

# 49. ResumeWorkflow Command Contract

## 49.1 Requirement ID

`SPEC-0420-CMD-035`

Resume MUST revalidate:

* Task state
* Task version compatibility
* classification
* approval
* input
* dependency graph
* active Execution observations
* cancellation
* capacity

Eligible Step states are then recalculated.

---

# 50. RequestWorkflowCancellation Command Contract

## 50.1 Requirement ID

`SPEC-0420-CMD-036`

## 50.2 Required Inputs

* Workflow ID
* expected version
* cancellation reason
* actor
* propagation policy
* idempotency key

## 50.3 Postconditions

* cancellation intent is durable
* Workflow becomes Cancelling
* active and queued Steps are marked for cancellation evaluation
* `WorkflowCancellationRequested` is emitted

---

# 51. RequestStepCancellation Command Contract

## 51.1 Requirement ID

`SPEC-0420-CMD-037`

A Step cancellation request MUST:

* identify active Execution
* preserve reason
* issue a separate authorized Execution cancellation command
* record unsupported cancellation
* preserve partial results
* preserve unknown external state

---

# 52. CompleteWorkflowCancellation Command Contract

## 52.1 Requirement ID

`SPEC-0420-CMD-038`

Cancellation completion MUST validate:

* active Execution outcomes
* queued dispatch cancellation
* unknown external state
* required compensation
* required Human review
* Step terminal states

Possible Workflow outcomes:

* Cancelled
* RemainCancelling
* Blocked
* Failed
* HumanReviewRequired

---

# 53. FailWorkflowStep Command Contract

## 53.1 Requirement ID

`SPEC-0420-CMD-039`

A Step may become Failed only when:

* retry is exhausted or prohibited
* recovery is exhausted or prohibited
* result is definitively failed
* required evidence exists
* policy permits terminal failure

`WorkflowStepFailed` is emitted.

---

# 54. SkipWorkflowStep Command Contract

## 54.1 Requirement ID

`SPEC-0420-CMD-040`

Skipping MUST require:

* policy eligibility
* actor authorization
* reason
* dependency impact evaluation
* acceptance impact evaluation
* audit where privileged

A mandatory Step MUST NOT be skipped by ordinary scheduling logic.

---

# 55. FailWorkflow Command Contract

## 55.1 Requirement ID

`SPEC-0420-CMD-041`

Workflow failure MUST record:

* normalized failure reason
* failed Step references
* recovery history
* retry history
* evidence
* Human review recommendation
* Task impact observation

The Workflow MUST NOT mutate Task state directly.

---

# 56. CompleteWorkflow Command Contract

## 56.1 Requirement ID

`SPEC-0420-CMD-042`

## 56.2 Preconditions

* Workflow is Running or an eligible resolving state
* all mandatory Steps are Completed
* optional skipped Steps are policy-valid
* no active Step remains
* no critical block remains
* no unresolved cancellation remains
* no critical unknown external state remains
* Workflow acceptance conditions are satisfied
* expected version matches

## 56.3 Postconditions

* Workflow becomes Completed
* completion summary is stored
* Step evidence references are preserved
* `WorkflowCompleted` is emitted

Workflow completion does not automatically complete the Task.

---

# 57. BeginWorkflowReplanning Command Contract

## 57.1 Requirement ID

`SPEC-0420-CMD-043`

Replanning MAY be triggered by:

* Task amendment
* stale Task version
* failed Step
* rejected result
* changed constraint
* changed classification
* Tool unavailability
* model unavailability
* Human request
* discovered dependency
* invalid plan assumption

The Workflow becomes Replanning.

---

# 58. ApplyWorkflowRevision Command Contract

## 58.1 Requirement ID

`SPEC-0420-CMD-044`

A Workflow revision MUST define:

* revision ID
* source Plan or Human amendment
* prior Workflow version
* added Steps
* removed or superseded Steps
* changed dependencies
* changed policies
* reason
* approval
* actor
* classification

Completed and historical Step records MUST remain immutable.

---

# 59. CompleteWorkflowReplanning Command Contract

## 59.1 Requirement ID

`SPEC-0420-CMD-045`

Replanning completion MUST:

* validate the revised graph
* validate Task version
* preserve prior revision history
* mark superseded pending Steps
* preserve active Execution handling
* re-evaluate readiness
* emit `WorkflowReplanned`

---

# 60. ArchiveWorkflow Command Contract

## 60.1 Requirement ID

`SPEC-0420-CMD-046`

Archival requires:

* terminal Workflow state
* no unresolved active Execution
* retention eligibility
* authorization where required

The Workflow becomes Archived.

---

# 61. RestoreWorkflow Command Contract

## 61.1 Requirement ID

`SPEC-0420-CMD-047`

Restoration MUST:

* verify archived state
* verify retention
* preserve archive history
* restore to a review-safe state
* avoid automatic scheduling
* emit `WorkflowRestored`

---

# 62. Workflow Validation Policy

## 62.1 Requirement ID

`SPEC-0420-POL-001`

The Workflow Validation Policy MUST evaluate:

* Task binding
* Step identity
* dependency graph
* terminal path
* acceptance conditions
* execution policy
* retry policy
* timeout policy
* approval policy
* classification
* concurrency policy

The decision MUST include reason codes.

---

# 63. Step Readiness Policy

## 63.1 Requirement ID

`SPEC-0420-POL-002`

The Step Readiness Policy MUST evaluate:

* predecessor completion
* dependency conditions
* required inputs
* approval
* classification
* cancellation
* suspension
* retry timing
* capacity
* Workflow state
* Step state
* external-state uncertainty

Possible decisions:

* Ready
* DependencyPending
* InputRequired
* ApprovalRequired
* CapacityUnavailable
* RetryDelayActive
* Blocked
* Suspended
* Cancelled
* InvalidState
* UnknownExternalState

---

# 64. Workflow Scheduling Policy

## 64.1 Requirement ID

`SPEC-0420-POL-003`

Scheduling MUST be deterministic for identical inputs.

The policy SHOULD consider:

* Step priority
* dependency depth
* critical path
* fairness
* resource class
* classification
* approval
* concurrency
* retry delay
* age
* Human priority override

Security and authorization outrank performance priority.

---

# 65. Workflow Concurrency Policy

## 65.1 Requirement ID

`SPEC-0420-POL-004`

Concurrency policy MUST define:

* maximum active Steps
* maximum active Steps by resource class
* mutually exclusive Step groups
* serialization keys
* project-wide limits
* classification-sensitive limits
* overload behavior

Concurrency limits MUST be configurable outside Domain code where practical.

---

# 66. Workflow Retry Policy

## 66.1 Requirement ID

`SPEC-0420-POL-005`

Retry policy MUST evaluate:

* failure category
* prior Attempt count
* idempotency
* external side-effect certainty
* approval validity
* classification
* timeout
* cancellation
* resource availability
* retry budget

Possible decisions:

* Retry
* RecoverFirst
* Replan
* FailStep
* AwaitApproval
* HumanReview
* Block

---

# 67. Workflow Recovery Policy

## 67.1 Requirement ID

`SPEC-0420-POL-006`

Recovery policy MUST evaluate:

* known Execution state
* unknown external state
* dispatcher lease loss
* worker loss
* result persistence
* outbox state
* compensation availability
* verification capability
* Human authority

---

# 68. Workflow Completion Policy

## 68.1 Requirement ID

`SPEC-0420-POL-007`

Workflow completion requires:

* mandatory Step completion
* valid skipped optional Steps
* no active Steps
* no critical unresolved block
* no critical unknown external state
* required evidence
* required Human acceptance
* valid Workflow revision

---

# 69. Workflow Cancellation Policy

## 69.1 Requirement ID

`SPEC-0420-POL-008`

Cancellation policy MUST evaluate:

* active Executions
* cancellation support
* external side effects
* compensation
* unknown state
* Human authority
* Step criticality
* approval
* timeout

---

# 70. Workflow Replanning Policy

## 70.1 Requirement ID

`SPEC-0420-POL-009`

Replanning policy MUST determine:

* whether replanning is required
* whether active Steps may continue
* whether queued Steps must be cancelled
* whether approval must be renewed
* whether completed Steps remain reusable
* whether prior evidence remains valid
* whether Task version remains compatible

---

# 71. Workflow Repository Port

## 71.1 Requirement ID

`SPEC-0420-REP-001`

The Workflow Repository MUST support:

* create Workflow
* load Workflow by ID
* save Workflow with expected version
* load archived Workflow
* query Workflow existence
* load transition history
* load Workflow revision history
* coordinate outbox persistence
* preserve classification

---

# 72. Workflow Repository Load Contract

Possible outcomes:

* Found
* NotFound
* Archived
* DeletedTombstone
* AccessDenied
* StorageUnavailable
* CorruptedState
* UnsupportedVersion

A partial Workflow MUST NOT be returned as valid.

---

# 73. Workflow Repository Save Contract

Save input MUST include:

* Workflow Aggregate
* expected version
* pending Domain Events
* correlation ID
* transaction context

Possible outcomes:

* Saved
* VersionConflict
* DuplicateIdentity
* ConstraintViolation
* StorageUnavailable
* TransactionFailed

---

# 74. Workflow Queries

Baseline queries include:

* GetWorkflow
* GetWorkflowState
* GetWorkflowDetails
* GetWorkflowSteps
* GetWorkflowStep
* GetWorkflowGraph
* GetWorkflowHistory
* GetWorkflowRevisionHistory
* GetReadySteps
* GetQueuedSteps
* GetRunningSteps
* GetBlockedSteps
* GetRetryPendingSteps
* GetRecoveringSteps
* GetAwaitingInputSteps
* GetAwaitingApprovalSteps
* GetWorkflowExecutionReferences
* GetWorkflowCompletionSummary
* GetWorkflowsByTask
* GetWorkflowsByState
* GetActiveWorkflows
* GetArchivedWorkflows

---

# 75. GetWorkflow Query Contract

## 75.1 Requirement ID

`SPEC-0420-QRY-001`

The result MAY include:

* Workflow ID
* Task ID
* Task version
* Plan ID
* Workflow state
* Workflow version
* classification
* Step summary
* dependency summary
* active Execution summary
* block summary
* cancellation summary
* completion summary
* freshness metadata

Authoritative current state SHOULD come from the Workflow Aggregate.

---

# 76. GetWorkflowGraph Query Contract

## 76.1 Requirement ID

`SPEC-0420-QRY-002`

The graph projection MUST include:

* Step IDs
* Step states
* dependency edges
* dependency conditions
* superseded Steps
* active revision
* cycle defect observation
* freshness
* classification

The graph projection is derived and non-authoritative.

---

# 77. GetReadySteps Query Contract

## 77.1 Requirement ID

`SPEC-0420-QRY-003`

The query MUST define:

* Workflow scope
* scheduling time
* capacity observation
* ordering
* pagination
* authorization
* classification
* freshness

A Ready projection MUST NOT replace the authoritative scheduling decision.

---

# 78. Workflow Event Family

The Workflow Specification defines:

* WorkflowCreated
* WorkflowStepAdded
* WorkflowStepUpdated
* WorkflowStepRemoved
* WorkflowDependencyAdded
* WorkflowDependencyRemoved
* WorkflowValidated
* WorkflowValidationFailed
* WorkflowMarkedReady
* WorkflowStarted
* WorkflowStepReady
* WorkflowStepQueued
* WorkflowStepDispatchStarted
* ExecutionAttachedToWorkflowStep
* WorkflowStepExecutionStarted
* WorkflowStepProgressRecorded
* WorkflowStepExecutionSucceeded
* WorkflowStepVerificationStarted
* WorkflowStepVerified
* WorkflowStepResultRejected
* WorkflowStepCompleted
* WorkflowStepExecutionFailed
* WorkflowStepRetryScheduled
* WorkflowStepRetryPending
* WorkflowStepRecoveryStarted
* WorkflowStepRecoveryCompleted
* WorkflowStepAwaitingInput
* WorkflowInputRecorded
* WorkflowStepAwaitingApproval
* WorkflowApprovalObserved
* WorkflowStepBlocked
* WorkflowStepUnblocked
* WorkflowBlocked
* WorkflowUnblocked
* WorkflowSuspended
* WorkflowResumed
* WorkflowCancellationRequested
* WorkflowStepCancellationRequested
* WorkflowStepCancelled
* WorkflowCancelled
* WorkflowStepFailed
* WorkflowStepSkipped
* WorkflowFailed
* WorkflowCompleted
* WorkflowReplanningStarted
* WorkflowRevisionApplied
* WorkflowReplanned
* WorkflowArchived
* WorkflowRestored

---

# 79. Workflow Event Envelope

Every Workflow Event MUST include:

* Event ID
* Event Type
* schema version
* Workflow ID
* Workflow version
* Task ID
* project ID
* occurred timestamp
* actor or component identity
* correlation ID
* causation ID where known
* classification
* payload

Secret values MUST NOT be included.

---

# 80. WorkflowCreated Event Contract

The payload SHOULD include:

* Workflow ID
* Task ID
* Task version
* Plan ID
* initial state
* Step count
* dependency count
* classification
* creator
* created timestamp

---

# 81. WorkflowStepQueued Event Contract

The payload SHOULD include:

* Workflow ID
* Step ID
* dispatch request ID
* execution policy reference
* queue time
* classification
* Workflow version

It MUST NOT contain raw secret material or provider credentials.

---

# 82. ExecutionAttachedToWorkflowStep Event Contract

The payload SHOULD include:

* Workflow ID
* Step ID
* Execution ID
* Execution Attempt ID
* execution request ID
* observed state
* attached timestamp

---

# 83. WorkflowStepCompleted Event Contract

The payload SHOULD include:

* Workflow ID
* Step ID
* Execution ID
* accepted Attempt ID
* verification decision
* evidence references
* completed timestamp
* Workflow revision

---

# 84. WorkflowCancellationRequested Event Contract

The payload SHOULD include:

* Workflow ID
* cancellation reason
* requested actor
* propagation policy
* active Step summary
* requested timestamp

The Event does not grant cancellation authority to subscribers.

---

# 85. WorkflowCompleted Event Contract

The payload SHOULD include:

* Workflow ID
* Task ID
* Task version
* Workflow revision
* completion summary reference
* mandatory Step result summary
* evidence references
* completed timestamp

---

# 86. Workflow Idempotency Contract

The following operations MUST support idempotency:

* CreateWorkflow
* QueueWorkflowStep
* AttachExecution
* RecordStepExecutionStarted
* RecordStepExecutionSucceeded
* RecordStepExecutionFailed
* ScheduleStepRetry
* RecordWorkflowInput
* RecordWorkflowApprovalObservation
* RequestWorkflowCancellation
* ApplyWorkflowRevision
* CompleteWorkflow

---

# 87. Dispatch Idempotency

Dispatch MUST preserve:

* dispatch request ID
* Workflow ID
* Step ID
* Workflow revision
* execution request payload hash
* resulting Execution ID
* completion state
* external operation reference where applicable

Duplicate dispatch MUST return or reconcile the prior result.

It MUST NOT create multiple unintended Executions.

---

# 88. Event Observation Idempotency

Execution and approval observations MUST deduplicate using stable identifiers.

Duplicate Events MUST:

* not create duplicate transitions
* not duplicate evidence
* not duplicate retry scheduling
* preserve prior result
* remain auditable

---

# 89. Workflow Concurrency Scenarios

The implementation MUST safely handle:

* two schedulers queueing the same Step
* cancellation racing with dispatch
* completion racing with retry scheduling
* replanning racing with Step completion
* suspension racing with queueing
* approval expiration racing with dispatch
* duplicate Execution attachment
* recovery racing with late result
* Workflow completion racing with final Step failure
* archive racing with recovery

---

# 90. Scheduler Ownership

A scheduler MAY use:

* optimistic concurrency
* lease
* partition ownership
* serialized command processing
* another documented coordination method

The chosen method MUST prevent duplicate business effects.

Scheduler ownership is an Infrastructure concern, but observable behavior is defined here.

---

# 91. Late Result Handling

A late Execution result MUST be reconciled using:

* Workflow ID
* Step ID
* Execution ID
* Attempt ID
* Workflow revision
* Step revision
* result timestamp
* current Step state

Possible decisions:

* AcceptCurrentResult
* PreserveAsHistoricalEvidence
* RejectStaleResult
* HumanReviewRequired
* CompensationRequired

A late result MUST NOT silently overwrite a newer accepted result.

---

# 92. Unknown External State

When Execution or external side-effect state is unknown:

* Step MUST NOT be marked Completed
* retry MUST be prohibited until policy permits
* external operation identity MUST be preserved
* status verification SHOULD be attempted
* Human review MAY be required
* Workflow MAY become Blocked or Recovering

Unknown is neither success nor failure.

---

# 93. Timeout Contract

Timeouts MAY apply to:

* queue wait
* dispatch
* Execution
* verification
* input wait
* approval wait
* retry delay
* recovery
* cancellation completion
* Workflow completion

Timeout behavior MUST be policy-driven and explicit.

---

# 94. Queue Timeout

When a queued Step exceeds its queue deadline, policy MAY decide:

* remain Queued
* return to Ready
* Block
* Retry queueing
* Replan
* Fail
* HumanReviewRequired

Queue timeout does not imply Execution failure when no Execution was created.

---

# 95. Dispatch Timeout

When dispatch times out:

* the system MUST determine whether Execution creation is known
* duplicate creation risk MUST be assessed
* dispatch request ID MUST be used for reconciliation
* Step MAY enter Recovering
* blind redispatch is prohibited when external state is unknown

---

# 96. Execution Timeout Observation

Execution timeout is owned by Execution Domain, but Workflow MUST define how it reacts.

Possible Workflow reactions:

* RetryPending
* Recovering
* Blocked
* Failed
* Replanning
* AwaitingApproval
* HumanReviewRequired

---

# 97. Verification Timeout

Verification timeout MAY cause:

* verification retry
* Human review
* Blocked state
* Step failure
* Workflow suspension

A successful Execution result remains preserved even when verification times out.

---

# 98. Approval Timeout

When approval expires:

* protected dispatch MUST remain prohibited
* Step MAY remain AwaitingApproval
* Step MAY become Blocked
* Workflow MAY fail or cancel by policy
* expired approval MUST remain auditable

---

# 99. Input Timeout

When required input is not received:

* Step MAY remain AwaitingInput
* Workflow MAY become Blocked
* Human notification MAY occur
* policy MAY fail, cancel, or replan
* the timeout decision MUST be recorded

---

# 100. Cancellation Propagation

Workflow cancellation MUST coordinate with:

* queued dispatch
* active Execution
* pending approval
* input requests
* scheduler
* recovery process
* external side-effect verification

Each target MUST receive an explicit authorized command or cancellation signal through its defined Port.

---

# 101. Cancellation Does Not Imply Rollback

Workflow cancellation:

* MUST preserve completed Step results
* MUST preserve external side effects
* MUST preserve Attempts
* MUST preserve evidence
* MUST identify compensation needs
* MUST identify unknown state
* MUST NOT claim rollback unless compensation succeeded

---

# 102. Workflow Security Requirements

Workflow operations MUST enforce:

* authenticated identity where required
* project authorization
* Task scope
* classification
* approval
* least privilege
* secure dispatch
* secret exclusion
* safe logging
* audit
* immutable history

---

# 103. Workflow Classification Requirements

Workflow classification MUST propagate to:

* Step definitions
* Execution requests
* Events
* read models
* Artifacts
* approval requests
* input requests
* audit records

A Step MAY be more restrictive than its Workflow.

A Step MUST NOT be less restrictive than required source material.

---

# 104. Workflow Secret Requirements

Workflow and Step state MUST NOT contain plaintext:

* passwords
* tokens
* API keys
* private keys
* secret environment values
* unrestricted credentials

Execution requests MAY contain Secret References under approved policy.

---

# 105. Workflow Approval Requirements

Approval is mandatory where required for:

* Frontier disclosure
* protected Tool use
* destructive actions
* privileged repository changes
* classification lowering
* external publication
* irreversible operations
* high-risk retries
* compensation actions

Approval MUST be validated immediately before protected dispatch where policy requires.

---

# 106. Human Authority

Human authority is final.

AI MAY:

* propose Workflow revisions
* recommend retries
* recommend recovery
* summarize failure
* propose Step acceptance

AI MUST NOT:

* approve its own dispatch
* broaden approval scope
* skip mandatory Steps without authority
* lower classification
* declare unknown state resolved without evidence
* mark Human-required acceptance complete

---

# 107. Workflow Audit Requirements

Audit is required for:

* approval use
* privileged dispatch
* Step skip override
* retry override
* cancellation override
* Workflow revision approval
* classification lowering
* destructive Tool scheduling
* Frontier escalation
* compensation
* unknown-state resolution
* archive restoration

---

# 108. Workflow Observability

Workflow operations SHOULD record:

* Workflow ID
* Workflow version
* Step ID
* Step state
* command ID
* dispatch request ID
* Execution ID
* Attempt ID
* actor or component
* duration
* result
* retry count
* correlation ID
* causation ID
* classification-safe diagnostics

---

# 109. Workflow Metrics

Possible metrics include:

* Workflows created
* Workflows started
* Workflows completed
* Workflows failed
* Workflows cancelled
* Steps ready
* Steps queued
* Steps running
* Steps completed
* Steps retried
* Steps recovered
* Steps blocked
* Steps awaiting approval
* Steps awaiting input
* scheduling latency
* queue latency
* Step execution latency
* verification latency
* Workflow completion latency
* version-conflict count
* duplicate dispatch count
* unknown-state count

Metrics are derived and non-authoritative.

---

# 110. Workflow Error Model

Baseline errors include:

* WorkflowNotFound
* WorkflowAlreadyExists
* WorkflowVersionConflict
* InvalidWorkflowState
* InvalidWorkflowTransition
* WorkflowValidationFailed
* WorkflowTaskVersionStale
* WorkflowDependencyInvalid
* WorkflowDependencyCycle
* WorkflowStepNotFound
* WorkflowStepAlreadyExists
* InvalidWorkflowStepState
* WorkflowStepNotReady
* WorkflowStepAlreadyQueued
* WorkflowStepExecutionMismatch
* WorkflowStepResultStale
* WorkflowApprovalRequired
* WorkflowApprovalInvalid
* WorkflowInputRequired
* WorkflowBlocked
* WorkflowSuspended
* WorkflowCancellationInProgress
* WorkflowRetryNotAllowed
* WorkflowRetryExhausted
* WorkflowRecoveryRequired
* WorkflowExternalStateUnknown
* WorkflowCompletionCriteriaUnsatisfied
* WorkflowAuthorizationDenied
* WorkflowClassificationViolation
* WorkflowIdempotencyConflict
* WorkflowPersistenceUnavailable
* WorkflowInternalFailure

---

# 111. Error Mapping Requirements

Each Workflow error MUST define:

* stable code
* category
* safe message
* retryability
* Workflow ID
* Step ID where applicable
* expected and actual version where safe
* correlation ID
* classification
* supporting detail reference

Infrastructure exceptions MUST be normalized.

---

# 112. Workflow Persistence Requirements

Persistence MUST preserve:

* Workflow identity
* Task reference
* Task version
* Plan reference
* Workflow state
* Workflow version
* Steps
* Step states
* dependency graph
* policy references
* approval requirements
* input requirements
* Execution references
* retry state
* recovery state
* blocks
* suspension
* cancellation
* completion
* failure
* revisions
* transition history
* timestamps
* correlation references

---

# 113. Workflow Revision History

Revision history MUST preserve:

* revision ID
* prior revision
* source
* actor
* reason
* Task version
* added Steps
* removed or superseded Steps
* dependency changes
* policy changes
* approval reference
* timestamp

---

# 114. Workflow Transition History

Transition history MUST preserve:

* Workflow or Step identity
* prior state
* resulting state
* command identity
* actor or component
* reason
* occurred timestamp
* Workflow version
* Event ID
* correlation ID

History MUST be immutable except governed redaction.

---

# 115. Workflow Outbox Requirements

Every Workflow state mutation producing an Integration Event MUST persist:

* Workflow state
* Workflow version
* Domain Event
* outbox record

within one local transaction.

Publication failure MUST NOT roll back committed Workflow state.

---

# 116. Workflow Inbox Requirements

Subscribers reacting to Workflow Events MUST:

* deduplicate Event IDs
* validate schema
* validate classification
* validate project scope
* process idempotently
* issue authorized commands
* preserve correlation and causation
* avoid direct Aggregate mutation

---

# 117. Workflow Read Models

Workflow read models MAY include:

* Workflow summary
* Workflow graph
* Step timeline
* active Step view
* queue view
* blocked Workflow view
* approval waiting view
* input waiting view
* retry view
* recovery view
* cancellation view
* completion evidence view
* archived Workflow view

Read models MUST report freshness where eventually consistent.

---

# 118. Scheduling Read Model

A scheduling projection MAY provide:

* Ready Steps
* queued Steps
* active capacity
* retry-eligible Steps
* blocked reasons
* approval state
* input state
* scheduling priority
* freshness position

The authoritative scheduling decision remains a command-side policy evaluation.

---

# 119. Workflow Integration Boundaries

Workflow integrates with:

* Task Application Service
* Context Manager
* Planner
* Execution Application Service
* Approval subsystem
* Event subsystem
* Artifact Store
* identity and authorization
* scheduler and dispatcher adapters

Workflow MUST NOT directly invoke:

* Tool provider
* model provider
* Git provider
* build system
* desktop automation
* external API SDK

---

# 120. Workflow and Task Contract

Workflow MUST reference:

* Task ID
* Task version used for planning
* Task classification
* Task acceptance criteria snapshot or reference

A Task amendment MAY make a Workflow stale.

Workflow MUST NOT mutate Task state.

Workflow completion MAY produce a Task-completion recommendation through a separate command or Event reaction.

---

# 121. Workflow and Planning Contract

Workflow creation or revision MAY derive from a Plan.

The Plan input MUST preserve:

* Plan ID
* Task ID
* Task version
* Context Package reference
* planning operation reference
* classification
* approval references

A Workflow MUST validate a Plan before accepting it.

---

# 122. Workflow and Execution Contract

Workflow requests Execution through an Execution Port.

The request SHOULD include:

* Workflow ID
* Workflow revision
* Step ID
* execution request ID
* Step purpose
* input references
* expected outputs
* Tool or capability requirement
* model or reasoning requirement where applicable
* timeout policy
* retry policy
* approval reference
* classification
* correlation

Execution owns Attempts and concrete execution state.

---

# 123. Workflow and Tool Contract

Workflow MAY reference a required Capability.

Workflow MUST NOT:

* resolve provider-specific Tool details inside Domain logic
* directly invoke a Tool
* own Tool health state
* own Tool permission state

Tool eligibility is resolved through Tool and Execution contracts.

---

# 124. Workflow and Agent Contract

An Agent MAY:

* propose Workflow Steps
* propose replanning
* analyze Step results
* recommend verification outcomes
* recommend retry or recovery

An Agent MUST NOT:

* directly mutate Workflow
* directly dispatch Steps
* grant approval
* bypass Human authority
* invoke Tools directly

---

# 125. Workflow and Knowledge Contract

Workflow results MAY create Knowledge Candidates.

The Candidate MUST preserve:

* Workflow ID
* Workflow revision
* Step ID
* Execution evidence
* provenance
* classification
* authority status

Workflow completion does not publish authoritative Knowledge.

---

# 126. Workflow and Event Contract

Workflow Events MUST follow:

* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0470-EventSpecification.md` when available

Until `0470` is completed, this document and `0370-EventModel.md` govern Workflow Events.

---

# 127. Acceptance Criteria

The Workflow implementation MUST satisfy the following baseline acceptance criteria.

1. A valid Workflow can be created in Draft.
2. duplicate CreateWorkflow returns the prior result.
3. conflicting duplicate payload is rejected.
4. duplicate Step identity is rejected.
5. dependency cycles are rejected.
6. invalid Workflow cannot become Ready.
7. valid Workflow can become Ready.
8. Ready Workflow can start.
9. only eligible Steps become Ready.
10. dependency completion unlocks successor evaluation.
11. duplicate Step dispatch does not create duplicate business effects.
12. Execution attachment is idempotent.
13. Execution success enters verification.
14. Execution success alone does not complete the Step.
15. accepted verification completes the Step.
16. rejected verification does not complete the Step.
17. retry creates a new Execution Attempt.
18. prior Attempts remain immutable.
19. unknown external state prevents blind retry.
20. Workflow can wait for input.
21. Workflow can wait for approval.
22. expired approval prevents protected dispatch.
23. Workflow can become Blocked.
24. Workflow can be suspended and resumed.
25. cancellation intent is durable.
26. cancellation does not imply rollback.
27. Workflow can be replanned.
28. replanning preserves prior Step history.
29. Workflow completes only when mandatory Steps complete.
30. Workflow completion does not directly complete Task.
31. every mutation increments Workflow version.
32. stale writes are rejected.
33. state and outbox are atomic.
34. classification is enforced.
35. secrets are excluded.
36. privileged operations are audited.
37. Workflow does not invoke Tools directly.
38. Workflow does not own Execution Attempt internals.

---

# 128. Core Acceptance Scenarios

## 128.1 Create Workflow

Given an authorized caller and a valid Step graph
When CreateWorkflow is executed
Then a Draft Workflow is persisted
And all Steps are Pending
And WorkflowCreated is stored in the outbox.

## 128.2 Dependency Cycle

Given Steps A, B, and C
And dependencies A to B and B to C
When a dependency from C to A is added
Then WorkflowDependencyCycle is returned
And no mutation occurs.

## 128.3 Step Scheduling

Given a Running Workflow
And Step B depends on completed Step A
And approval and input requirements are satisfied
When scheduling is evaluated
Then Step B becomes Ready.

## 128.4 Duplicate Dispatch

Given a queued Step with dispatch request ID D
When dispatch request D is processed twice
Then only one Execution business effect is accepted
And the prior result is returned or reconciled.

## 128.5 Verification

Given a Step whose Execution succeeded
When verification rejects its result
Then the Step does not become Completed
And retry, recovery, replanning, blocking, or failure policy is evaluated.

## 128.6 Cancellation Race

Given a Running Step
When completion and cancellation are processed concurrently
Then optimistic concurrency permits at most one accepted transition
And the other command re-evaluates current state.

## 128.7 Late Result

Given a superseded Step revision
When a late Execution result arrives
Then it is preserved as historical evidence or rejected as stale
And it does not overwrite the current Step result.

---

# 129. Domain Test Requirements

Domain tests MUST cover:

* Workflow creation
* invalid creation
* Step identity
* dependency graph
* cycle detection
* validation
* Ready transition
* start
* Step readiness
* queueing
* dispatch
* Execution attachment
* Running transition
* verification
* completion
* rejection
* retry
* recovery
* input waiting
* approval waiting
* blocking
* suspension
* cancellation
* failure
* skip
* replanning
* Workflow completion
* archival
* restoration
* invalid transitions
* version conflict

---

# 130. Application Service Test Requirements

Application Service tests MUST cover:

* authorization
* Workflow load
* policy evaluation
* Aggregate command
* Repository save
* outbox atomicity
* Execution Port invocation
* dispatch idempotency
* Event observation idempotency
* cancellation propagation
* approval validation
* audit
* error normalization
* correlation and causation

---

# 131. Persistence Test Requirements

Persistence tests MUST cover:

* Workflow round trip
* Step collection
* dependency graph
* Step states
* Execution references
* retry state
* recovery state
* blocks
* approval requirements
* input requirements
* cancellation
* completion
* failure
* revisions
* transition history
* version conflict
* transaction rollback
* outbox atomicity
* archival
* restoration

---

# 132. Scheduler Test Requirements

Scheduler tests MUST cover:

* dependency evaluation
* fairness
* concurrency limit
* mutual exclusion
* retry delay
* approval gating
* input gating
* cancellation gating
* suspension gating
* duplicate scheduler race
* capacity exhaustion
* stale scheduling projection
* classification filtering

---

# 133. Security Test Requirements

Security tests MUST cover:

* unauthorized Workflow creation
* unauthorized start
* unauthorized dispatch
* invalid approval
* expired approval
* classification lowering denial
* restricted Step query
* secret-bearing request rejection
* privileged Step skip audit
* cancellation override audit
* Frontier dispatch approval
* cross-project Workflow access denial

---

# 134. Concurrency Test Requirements

Concurrency tests MUST cover:

* two schedulers queueing the same Step
* queue versus cancellation
* dispatch versus suspension
* completion versus retry
* replanning versus completion
* approval expiration versus dispatch
* recovery versus late result
* Workflow completion versus final Step failure
* archive versus recovery
* duplicate Execution attachment

---

# 135. Idempotency Test Requirements

Idempotency tests MUST cover:

* duplicate Workflow creation
* duplicate queueing
* duplicate dispatch
* duplicate Execution attachment
* duplicate Execution result
* duplicate approval observation
* duplicate input recording
* duplicate cancellation request
* duplicate revision application
* conflicting payload

---

# 136. Recovery Test Requirements

Recovery tests MUST cover:

* Workflow commit before Event publication
* dispatcher crash after Execution creation
* lost dispatch response
* worker loss
* late result
* unknown external state
* recovery status query
* outbox replay
* duplicate Event delivery
* partial cancellation
* stale read model
* revision application failure

---

# 137. Event Test Requirements

Event tests MUST verify:

* Event ID uniqueness
* Workflow ID
* Workflow version
* Task ID
* Step ID where applicable
* schema version
* correlation
* causation
* classification
* payload minimization
* secret exclusion
* outbox persistence
* duplicate delivery safety
* replay behavior

---

# 138. Architecture Test Requirements

Architecture tests MUST verify:

* Workflow Domain does not reference Tool SDKs
* Workflow Domain does not reference model-provider SDKs
* Workflow does not own Execution Attempt internals
* Workflow does not mutate Task Aggregate
* Workflow Event does not grant permission
* Repository contracts remain provider-neutral
* dispatcher adapter remains outside Domain
* scheduler Infrastructure does not bypass Workflow commands

---

# 139. Performance Requirements

Workflow performance requirements MAY define:

* scheduling latency
* maximum Step count
* maximum dependency count
* graph validation duration
* dispatch latency
* queue depth
* active Step capacity
* Event publication latency
* read-model lag
* recovery scan interval

Exact values belong to Configuration or performance baselines.

---

# 140. Backpressure Requirements

Workflow scheduling and dispatch MUST define:

* capacity
* queue limit
* rejection behavior
* retry-after observation
* fairness
* overload signaling
* priority behavior
* Human visibility

Unbounded dispatch queues are prohibited unless explicitly justified.

---

# 141. Compatibility Requirements

Compatibility applies to:

* Workflow states
* Step states
* command semantics
* query semantics
* Event schemas
* dependency semantics
* scheduling decisions
* retry decisions
* recovery decisions
* error codes
* read-model fields

Changed semantic meaning is breaking.

---

# 142. Migration Requirements

Workflow migration MUST preserve:

* Workflow ID
* Task ID
* Task version
* Plan ID
* Workflow state
* Workflow version
* Step IDs
* Step states
* dependency graph
* execution references
* retry history
* recovery history
* approval references
* input requirements
* blocks
* cancellation
* completion
* failure
* revisions
* transition history
* Event references
* classification

Migration MUST detect invalid graph or state combinations.

---

# 143. Initial Implementation Baseline

The initial implementation SHOULD provide:

* Workflow Aggregate
* Workflow Step Entity
* Workflow Application Service
* Workflow Repository Port
* CreateWorkflow
* validation
* readiness
* start
* Step dependency evaluation
* Step readiness
* queueing
* dispatch coordination
* Execution attachment
* Execution observation
* verification
* Step completion
* retry
* recovery
* input waiting
* approval waiting
* blocking
* suspension
* cancellation
* failure
* replanning
* Workflow completion
* queries
* Events
* optimistic concurrency
* idempotency
* outbox
* authorization
* audit
* tests

---

# 144. Future Evolution

Future Workflow capabilities MAY include:

* reusable Workflow templates
* nested Workflows
* reusable subgraphs
* dynamic fan-out
* dynamic fan-in
* richer compensation
* portfolio scheduling
* cross-project Workflow coordination
* distributed scheduler partitions
* remote worker affinity
* cost-aware scheduling
* energy-aware scheduling
* Human review queues
* formal Workflow simulation

Future additions MUST preserve:

* Aggregate ownership
* Human authority
* Local First
* provider-neutral contracts
* optimistic concurrency
* idempotent dispatch
* immutable history
* explicit unknown state

---

# 145. Out of Scope

This Specification does not select:

* scheduler product
* queue product
* database
* ORM
* Event Bus
* API protocol
* exact Step ID representation
* exact Workflow ID representation
* exact timeout values
* exact retry limits
* exact worker lease duration
* exact queue priority algorithm
* exact observability vendor
* exact deployment strategy

---

# 146. Downstream Traceability

This document will be referenced by:

* Workflow API Specification
* Workflow implementation
* Workflow Application Service
* scheduler
* dispatcher
* Workflow Repository implementation
* Workflow read models
* Workflow Event contracts
* Workflow authorization tests
* Workflow persistence tests
* Workflow integration tests
* Workflow-related ADRs

---

# 147. References

* `AGENTS.md`
* `Agent09_Custom_GPT_Handoff.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* Architecture document set

---

# 148. Final Principle

A Workflow is the authoritative coordination model for converting an approved Task intent into governed, observable, recoverable execution.

Its Specification must ensure that execution is:

* dependency-safe
* approval-aware
* classification-safe
* idempotent
* versioned
* observable
* recoverable
* cancellation-aware
* evidence-driven
* provider-neutral
* never silently duplicated
* never completed without verification
* never allowed to override Human authority
