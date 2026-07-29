# 0410-TaskSpecification.md

---

# Document Metadata

| Field                 | Value                                                                                                                                                                     |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document              | Task Specification                                                                                                                                                        |
| Document ID           | SPEC-0410                                                                                                                                                                 |
| Version               | 1.0.0                                                                                                                                                                     |
| Status                | Draft                                                                                                                                                                     |
| Owner                 | Agent09 Specification Team                                                                                                                                                |
| Primary Domain Source | `docs/03-Domain/0310-TaskModel.md`                                                                                                                                        |
| Depends On            | `AGENTS.md`, `Agent09_Custom_GPT_Handoff.md`, `docs/04-Specification/0400-SpecificationOverview.md`, Architecture documents `0210`–`0290`, Domain documents `0300`–`0370` |
| Last Updated          | 2026-07-29                                                                                                                                                                |

---

# 1. Purpose

This document defines the implementation-ready behavioral contracts for the Agent09 Task Domain.

It specifies:

* Task Application Service behavior
* Task Aggregate loading and persistence
* Task creation
* readiness validation
* activation
* amendment
* priority
* ownership
* classification
* constraints
* acceptance criteria
* relationships
* decomposition
* input waiting
* approval waiting
* blocking
* suspension
* cancellation
* failure
* completion
* reopening
* archival
* restoration
* commands
* queries
* Events
* policies
* validation
* authorization
* idempotency
* optimistic concurrency
* timeout
* cancellation propagation
* persistence
* outbox behavior
* audit
* observability
* error contracts
* acceptance criteria
* test scenarios

This Specification translates `0310-TaskModel.md` into contracts that can be implemented without redefining Task Domain meaning.

---

# 2. Scope

This document covers:

* Task Aggregate behavior
* Task Application Service
* Task command handling
* Task query handling
* Task state transitions
* Task lifecycle
* Task relationships
* Task decomposition
* Task readiness
* Task acceptance criteria
* Task constraints
* Task amendments
* Task ownership
* Task priority
* Task classification
* Task input requirements
* Task approval requirements
* Task blocking
* Task suspension
* Task cancellation
* Task completion
* Task reopening
* Task archival
* Task persistence
* Task Events
* Task read models
* Task authorization
* Task audit
* Task observability
* Task acceptance tests

---

# 3. Non-Goals

This document does not define:

* Workflow Step execution
* Tool Invocation
* Model Invocation
* Context Package construction
* Plan generation
* UI layout
* HTTP endpoint paths
* JSON property names
* database tables
* ORM mappings
* Event Bus product
* exact retry count
* exact timeout duration
* exact authorization technology
* exact identity-provider technology
* exact queue implementation
* exact source-code class names

These details belong to Workflow, Execution, Tool, Agent, API, Development, Deployment, Configuration, Security, or ADR documents.

---

# 4. Upstream Traceability

## 4.1 Primary Domain Source

* `docs/03-Domain/0310-TaskModel.md`

## 4.2 Related Domain Sources

* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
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

## 4.4 Specification Source

* `docs/04-Specification/0400-SpecificationOverview.md`

---

# 5. Task Definition

A Task represents a governed unit of engineering intent.

A Task defines:

* desired outcome
* scope
* acceptance criteria
* constraints
* priority
* classification
* ownership
* relationships
* lifecycle
* Human authority

A Task does not:

* execute Tools
* invoke models
* schedule Workflow Steps
* own Tool Invocation state
* own Execution Attempt state
* grant approval
* infer completion from an Event alone

---

# 6. Task Aggregate

The Task Aggregate is the authoritative owner of Task state.

The Aggregate MUST own:

* Task ID
* title
* intent
* outcome
* scope
* state
* priority
* owner
* classification
* constraints
* acceptance criteria
* relationships
* parent and child references
* blocking information
* input requirements
* approval requirements
* cancellation intent
* completion evidence references
* failure information
* version
* transition history

The Aggregate MUST NOT own:

* Workflow state
* Execution state
* Tool state
* model provider state
* Context Package content
* Knowledge Entry state
* Approval Aggregate state

---

# 7. Task Application Service

The Task Application Service coordinates Task use cases.

It MUST:

1. authenticate or identify the caller where required
2. authorize the requested action
3. validate request structure
4. load the Task Aggregate when required
5. load supporting policy inputs
6. invoke the appropriate Domain operation
7. persist Task state with optimistic concurrency
8. persist Domain Events through the transactional outbox
9. record required audit evidence
10. return a provider-neutral result

It MUST NOT:

* mutate Task state directly
* bypass Domain transition rules
* infer approval from an Event
* silently resolve version conflicts
* treat AI output as Human authority
* expose infrastructure-specific types

---

# 8. Task Identity Contract

Every Task MUST have a stable Task ID.

The Task ID:

* MUST be assigned once
* MUST be immutable
* MUST be unique within Task scope
* MUST remain stable across reopening
* MUST remain stable across archival and restoration
* MUST remain distinct from Workflow ID
* MUST remain distinct from Execution ID
* MUST remain distinct from external issue ID

An external issue or work-item ID MAY be stored as a relationship or external reference.

---

# 9. Task Version Contract

The Task Aggregate MUST use optimistic concurrency.

Every successful mutation MUST increment Task version.

A modifying command MUST include:

* Task ID
* expected Task version
* command identity or idempotency key where retryable

A version mismatch MUST return `TaskVersionConflict`.

The implementation MUST NOT silently overwrite newer Task state.

---

# 10. Task States

The baseline Task states are:

* Draft
* Ready
* Active
* AwaitingInput
* AwaitingApproval
* Blocked
* Suspended
* Cancelling
* Cancelled
* Failed
* Completed
* Reopened
* Archived

State names MUST preserve the meaning defined by `0310-TaskModel.md`.

---

# 11. Terminal and Non-Terminal States

The following are terminal for normal processing:

* Cancelled
* Failed
* Completed
* Archived

`Reopened` re-enters active lifecycle processing through an explicit transition.

A terminal Task MUST NOT accept ordinary mutating commands except commands explicitly allowed for:

* reopening
* archival
* restoration
* metadata correction
* governed redaction

---

# 12. State Transition Contract

Each Task transition MUST define:

* initiating command
* caller authorization
* current allowed state
* required inputs
* preconditions
* resulting state
* version increment
* emitted Domain Event
* audit requirement
* error outcomes

Invalid transitions MUST return `InvalidTaskTransition`.

---

# 13. CreateTask Command Contract

## 13.1 Requirement ID

`SPEC-0410-CMD-001`

## 13.2 Purpose

Creates a new Task in `Draft`.

## 13.3 Required Inputs

* Task ID or Task ID creation request
* title
* intent
* desired outcome
* project scope
* classification
* creator identity
* idempotency key
* correlation ID

## 13.4 Optional Inputs

* description
* initial priority
* initial owner
* initial constraints
* initial acceptance criteria
* parent Task ID
* external references
* due-date observation
* labels

## 13.5 Preconditions

* caller is authorized to create Tasks in the project
* Task identity is not already used
* classification is valid
* parent Task exists when specified
* parent relationship does not violate project scope
* secret values are not embedded
* required fields pass structural validation

## 13.6 Postconditions

* Task exists in `Draft`
* Task version is initialized
* initial constraints and criteria are preserved
* parent relationship is recorded when valid
* `TaskCreated` is emitted
* outbox record is created atomically

## 13.7 Idempotency

A repeated command with the same idempotency key and identical payload MUST return the prior Task result.

A repeated key with different payload MUST return `TaskIdempotencyConflict`.

---

# 14. ValidateTaskReadiness Command Contract

## 14.1 Requirement ID

`SPEC-0410-CMD-002`

## 14.2 Purpose

Evaluates whether a Draft or Reopened Task is sufficiently defined to become Ready.

## 14.3 Preconditions

* Task exists
* current state permits readiness validation
* expected version matches
* caller is authorized
* cancellation is not active

## 14.4 Validation Inputs

* intent completeness
* desired outcome
* scope
* classification
* required acceptance criteria
* required constraints
* unresolved critical questions
* required ownership
* relationship consistency
* blocking conditions
* approval prerequisites

## 14.5 Outcomes

* ReadyEligible
* MissingInput
* MissingAcceptanceCriteria
* MissingOwner
* InvalidScope
* InvalidRelationship
* ApprovalRequired
* ClassificationInvalid
* Blocked
* NotEligible

## 14.6 Events

* `TaskReadinessValidated`
* `TaskReadinessValidationFailed` when a durable failure record is required

Readiness validation MUST NOT automatically activate the Task.

---

# 15. MarkTaskReady Command Contract

## 15.1 Requirement ID

`SPEC-0410-CMD-003`

## 15.2 Preconditions

* Task is Draft or Reopened
* readiness validation passed
* expected version matches
* no unresolved blocking issue exists
* required owner exists where policy requires
* classification is valid

## 15.3 Postconditions

* state becomes Ready
* version increments
* readiness evidence is stored
* `TaskMarkedReady` is emitted

---

# 16. ActivateTask Command Contract

## 16.1 Requirement ID

`SPEC-0410-CMD-004`

## 16.2 Preconditions

* Task is Ready
* expected version matches
* caller is authorized
* no cancellation intent exists
* no blocking condition exists
* required approval is valid or not required

## 16.3 Postconditions

* state becomes Active
* activation timestamp is recorded
* `TaskActivated` is emitted

Activation MUST NOT create a Workflow automatically inside the Task Aggregate.

A subscriber or Application Service MAY issue a separate command to planning or Workflow components.

---

# 17. AmendTask Command Contract

## 17.1 Requirement ID

`SPEC-0410-CMD-005`

## 17.2 Purpose

Applies an explicit Task amendment.

## 17.3 Required Inputs

* Task ID
* expected version
* amendment type
* amendment content
* actor
* reason
* idempotency key

## 17.4 Allowed Amendment Types

* IntentChange
* OutcomeChange
* ScopeChange
* ConstraintChange
* AcceptanceCriteriaChange
* PriorityChange
* OwnershipChange
* ClassificationChange
* RelationshipChange
* MetadataChange

## 17.5 Rules

* material amendments MUST preserve prior values
* material amendments MAY require readiness revalidation
* scope expansion MAY require approval
* classification lowering MUST require governed authorization
* active Workflow impact MUST be evaluated outside the Task Aggregate
* amendment MUST emit `TaskAmended`

A material amendment MUST NOT silently rewrite history.

---

# 18. ChangeTaskPriority Command Contract

## 18.1 Requirement ID

`SPEC-0410-CMD-006`

## 18.2 Inputs

* Task ID
* expected version
* new priority
* reason
* actor

## 18.3 Rules

* caller MUST be authorized
* priority value MUST be valid
* terminal archived Task cannot be reprioritized
* prior priority MUST be preserved in history

## 18.4 Event

* `TaskPriorityChanged`

Priority does not override security, approval, or classification policy.

---

# 19. ChangeTaskOwner Command Contract

## 19.1 Requirement ID

`SPEC-0410-CMD-007`

## 19.2 Inputs

* Task ID
* expected version
* new owner
* reason
* actor

## 19.3 Preconditions

* new owner identity is valid
* owner is eligible for project scope
* actor is authorized
* Task is not Archived unless restoration workflow permits

## 19.4 Event

* `TaskOwnerChanged`

AI MAY be recorded as an assigned execution role but MUST NOT replace final Human authority.

---

# 20. ChangeTaskClassification Command Contract

## 20.1 Requirement ID

`SPEC-0410-CMD-008`

## 20.2 Rules

* raising classification MAY be performed by authorized policy
* lowering classification MUST require explicit authority
* source data classification MUST be considered
* related Artifacts, Events, and Context references MUST be reevaluated
* classification history MUST be retained
* audit is mandatory for lowering classification

## 20.3 Event

* `TaskClassificationChanged`

---

# 21. AddTaskConstraint Command Contract

## 21.1 Requirement ID

`SPEC-0410-CMD-009`

## 21.2 Constraint Types

* Technical
* Security
* Privacy
* Time
* Resource
* Tool
* Platform
* Process
* Approval
* ExternalSystem
* HumanPreference
* Compliance

## 21.3 Rules

* constraint identity MUST be stable
* constraint source MUST be recorded
* conflicting constraints MUST be visible
* security constraints outrank lower-precedence preferences
* adding a material constraint MAY invalidate readiness

## 21.4 Event

* `TaskConstraintAdded`

---

# 22. RemoveTaskConstraint Command Contract

## 22.1 Requirement ID

`SPEC-0410-CMD-010`

## 22.2 Preconditions

* constraint exists
* actor is authorized
* constraint is removable
* removal does not violate higher authority
* expected version matches

## 22.3 Postconditions

* constraint becomes inactive or removed according to retention policy
* reason is preserved
* readiness MAY require reevaluation
* `TaskConstraintRemoved` is emitted

Security or governance constraints MUST NOT be removed by ordinary Task commands.

---

# 23. AddAcceptanceCriterion Command Contract

## 23.1 Requirement ID

`SPEC-0410-CMD-011`

## 23.2 Required Inputs

* criterion ID
* description
* verification method
* required evidence type
* mandatory flag
* source
* actor

## 23.3 Rules

* criterion MUST be testable
* criterion MUST be scoped to the Task
* criterion MUST NOT require prohibited behavior
* verification method MUST be explicit
* duplicate criterion identity MUST be rejected

## 23.4 Event

* `AcceptanceCriterionAdded`

---

# 24. UpdateAcceptanceCriterion Command Contract

## 24.1 Requirement ID

`SPEC-0410-CMD-012`

A material criterion change MUST:

* preserve prior version
* record actor and reason
* trigger completion reevaluation
* MAY trigger Workflow replanning
* emit `AcceptanceCriterionUpdated`

A completed Task MUST NOT have criteria silently modified.

Material change after completion requires reopening or a governed correction path.

---

# 25. RemoveAcceptanceCriterion Command Contract

## 25.1 Requirement ID

`SPEC-0410-CMD-013`

Removal MUST require:

* criterion identity
* expected Task version
* reason
* actor authorization
* policy validation

Removal of a mandatory criterion from an Active Task MAY require approval.

The prior criterion MUST remain in history.

---

# 26. AddTaskRelationship Command Contract

## 26.1 Requirement ID

`SPEC-0410-CMD-014`

## 26.2 Relationship Types

* ParentOf
* ChildOf
* DependsOn
* RequiredBy
* Blocks
* BlockedBy
* RelatedTo
* Duplicates
* Supersedes
* SupersededBy

## 26.3 Rules

* target Task MUST exist unless external reference policy permits otherwise
* cross-project relationship requires authorization
* self-relationship is prohibited
* dependency cycles are prohibited
* inverse relationship MUST be consistent
* relationship source and reason MUST be recorded

## 26.4 Event

* `TaskRelationshipAdded`

---

# 27. RemoveTaskRelationship Command Contract

## 27.1 Requirement ID

`SPEC-0410-CMD-015`

Removal MUST:

* identify the relationship
* validate authorization
* preserve history
* re-evaluate readiness and blocking
* emit `TaskRelationshipRemoved`

A relationship required by policy MUST NOT be removed through an ordinary command.

---

# 28. DecomposeTask Command Contract

## 28.1 Requirement ID

`SPEC-0410-CMD-016`

## 28.2 Purpose

Creates governed child Task relationships from one parent Task.

## 28.3 Required Inputs

* parent Task ID
* expected version
* child Task definitions or child references
* decomposition rationale
* actor
* idempotency key

## 28.4 Preconditions

* parent exists
* actor is authorized
* child definitions are valid
* no cycle is created
* project scope is valid
* parent state permits decomposition

## 28.5 Postconditions

* child relationships are created
* decomposition record is preserved
* parent version increments
* `TaskDecomposed` is emitted

Decomposition MUST NOT automatically mark the parent completed.

---

# 29. RecordTaskInputRequirement Command Contract

## 29.1 Requirement ID

`SPEC-0410-CMD-017`

A Task input requirement MUST define:

* requirement ID
* question or missing fact
* reason
* requested actor or source
* required classification
* blocking flag
* due observation
* created timestamp

The command MAY transition the Task to AwaitingInput.

---

# 30. MarkTaskAwaitingInput Command Contract

## 30.1 Requirement ID

`SPEC-0410-CMD-018`

## 30.2 Preconditions

* unresolved input requirement exists
* current state permits waiting
* expected version matches

## 30.3 Postconditions

* state becomes AwaitingInput
* blocking input references are stored
* `TaskAwaitingInput` is emitted

---

# 31. RecordTaskInput Command Contract

## 31.1 Requirement ID

`SPEC-0410-CMD-019`

Input recording MUST:

* identify the requirement
* identify the source
* preserve classification
* preserve provenance
* validate content
* exclude secret values where ordinary input is expected
* mark requirement resolved when valid
* emit `TaskInputRecorded`

The Task MAY return to Ready or Active only through an explicit transition.

---

# 32. MarkTaskAwaitingApproval Command Contract

## 32.1 Requirement ID

`SPEC-0410-CMD-020`

Approval waiting MUST define:

* approval purpose
* target operation
* requested scope
* classification
* approver role
* expiration expectation
* related Workflow or reasoning reference where applicable

The Task stores an approval reference, not approval authority.

## 32.2 Event

* `TaskAwaitingApproval`

---

# 33. RecordTaskApprovalObservation Command Contract

## 33.1 Requirement ID

`SPEC-0410-CMD-021`

This command records an observation of Approval Aggregate state.

It MUST validate:

* Approval ID
* target Task
* approved operation
* scope
* expiration
* revocation
* classification
* version binding

An approval Event alone MUST NOT be treated as sufficient without validation.

---

# 34. BlockTask Command Contract

## 34.1 Requirement ID

`SPEC-0410-CMD-022`

## 34.2 Required Inputs

* block ID
* block category
* reason
* source
* severity
* blocking flag
* evidence reference
* actor

## 34.3 Block Categories

* Dependency
* Input
* Approval
* ToolUnavailable
* Environment
* Security
* Policy
* ExternalSystem
* Resource
* HumanDecision
* UnknownExternalState
* Other

## 34.4 Postconditions

* state becomes Blocked when block is effective
* block record is stored
* prior state is preserved
* `TaskBlocked` is emitted

---

# 35. UnblockTask Command Contract

## 35.1 Requirement ID

`SPEC-0410-CMD-023`

## 35.2 Preconditions

* block exists
* resolution evidence exists
* actor is authorized
* dependent condition is resolved
* expected version matches

## 35.3 Postconditions

* block becomes resolved
* Task returns to an eligible prior or reevaluated state
* `TaskUnblocked` is emitted

Unblocking MUST NOT bypass readiness or approval requirements.

---

# 36. SuspendTask Command Contract

## 36.1 Requirement ID

`SPEC-0410-CMD-024`

Suspension MUST record:

* reason
* actor
* requested duration when known
* prior state
* active Workflow references
* cancellation policy observation

## 36.2 Event

* `TaskSuspended`

Suspension does not imply Workflow or Execution cancellation.

Application coordination MUST propagate appropriate commands separately.

---

# 37. ResumeTask Command Contract

## 37.1 Requirement ID

`SPEC-0410-CMD-025`

Resume MUST:

* verify the suspension remains resumable
* revalidate classification
* revalidate readiness
* revalidate approval
* revalidate blocking state
* revalidate relationships
* restore an eligible state
* emit `TaskResumed`

---

# 38. RequestTaskCancellation Command Contract

## 38.1 Requirement ID

`SPEC-0410-CMD-026`

## 38.2 Required Inputs

* Task ID
* expected version
* cancellation reason
* actor
* propagation policy
* idempotency key

## 38.3 Preconditions

* caller is authorized
* Task is cancellable
* cancellation has not completed

## 38.4 Postconditions

* cancellation intent is durable
* state becomes Cancelling when propagation is required
* `TaskCancellationRequested` is emitted

The Event does not itself grant Workflow or Execution cancellation authority.

---

# 39. CompleteTaskCancellation Command Contract

## 39.1 Requirement ID

`SPEC-0410-CMD-027`

Cancellation completion MUST validate:

* required Workflow cancellation outcomes
* required Execution cancellation outcomes
* external side-effect observations
* approval or compensation requirements
* unresolved unknown state

Possible outcomes:

* Cancelled
* RemainCancelling
* Blocked
* Failed
* HumanReviewRequired

## 39.2 Event

* `TaskCancelled`

---

# 40. FailTask Command Contract

## 40.1 Requirement ID

`SPEC-0410-CMD-028`

Failure MUST record:

* normalized failure category
* reason
* source
* evidence references
* retry or reopening recommendation
* actor or component
* timestamp

Task failure MUST NOT erase Workflow or Execution history.

## 40.2 Event

* `TaskFailed`

---

# 41. CompleteTask Command Contract

## 41.1 Requirement ID

`SPEC-0410-CMD-029`

## 41.2 Preconditions

* Task is Active, Blocked under governed completion policy, or an otherwise eligible state
* all mandatory acceptance criteria are satisfied
* required evidence exists
* required Workflow outcome exists where applicable
* required Human acceptance exists where policy requires
* no unresolved critical block exists
* no unresolved cancellation exists
* no critical unknown external state exists
* expected version matches

## 41.3 Postconditions

* state becomes Completed
* completion outcome is stored
* evidence references are preserved
* completion timestamp is stored
* `TaskCompleted` is emitted

Completion MUST NOT be inferred only from a Tool success Event.

---

# 42. Completion Evidence Contract

Completion evidence MAY include:

* Workflow completion reference
* Execution result reference
* Artifact reference
* test result
* build result
* Git commit reference
* remote branch verification
* screenshot comparison
* Human acceptance
* approval reference
* Knowledge publication reference

Evidence MUST be traceable and classified.

---

# 43. ReopenTask Command Contract

## 43.1 Requirement ID

`SPEC-0410-CMD-030`

## 43.2 Preconditions

* Task is Completed, Failed, or Cancelled where policy permits
* actor is authorized
* reopening reason exists
* new or unresolved work is identified
* expected version matches

## 43.3 Postconditions

* state becomes Reopened
* prior terminal outcome remains historical
* readiness must be revalidated
* `TaskReopened` is emitted

Reopening MUST NOT rewrite the original completion or failure record.

---

# 44. ArchiveTask Command Contract

## 44.1 Requirement ID

`SPEC-0410-CMD-031`

## 44.2 Preconditions

* Task is eligible for archival
* retention policy permits archival
* active processing is absent
* actor is authorized where required

## 44.3 Postconditions

* state becomes Archived
* active retrieval excludes the Task by default
* history remains available
* `TaskArchived` is emitted

---

# 45. RestoreTask Command Contract

## 45.1 Requirement ID

`SPEC-0410-CMD-032`

Restoration MUST:

* verify archival state
* verify retention
* validate authorization
* restore to an eligible historical or review state
* preserve archival history
* emit `TaskRestored`

Restoration does not imply immediate activation.

---

# 46. Task Readiness Policy

## 46.1 Requirement ID

`SPEC-0410-POL-001`

The Task Readiness Policy MUST evaluate:

* intent
* desired outcome
* scope
* owner
* priority
* classification
* constraints
* acceptance criteria
* relationships
* unresolved questions
* blocking conditions
* approval prerequisites

## 46.2 Decisions

* Ready
* MissingInput
* MissingAcceptanceCriteria
* MissingOwner
* InvalidScope
* InvalidClassification
* RelationshipConflict
* Blocked
* ApprovalRequired
* NotReady

The decision MUST include reason codes.

---

# 47. Task Completion Policy

## 47.1 Requirement ID

`SPEC-0410-POL-002`

The Task Completion Policy MUST evaluate:

* mandatory acceptance criteria
* required evidence
* Workflow outcome
* unresolved blocks
* cancellation
* unknown external state
* Human acceptance
* approval
* classification
* active child Tasks where relevant

## 47.2 Decisions

* Complete
* MissingEvidence
* CriteriaUnsatisfied
* WorkflowIncomplete
* HumanAcceptanceRequired
* ApprovalRequired
* UnknownStateBlocksCompletion
* ActiveChildTaskBlocksCompletion
* NotEligible

---

# 48. Task Amendment Policy

## 48.1 Requirement ID

`SPEC-0410-POL-003`

The Task Amendment Policy MUST determine whether a change:

* is metadata-only
* requires readiness reevaluation
* requires Workflow replanning
* requires approval
* invalidates completion
* requires reopening
* is prohibited

---

# 49. Task Cancellation Policy

## 49.1 Requirement ID

`SPEC-0410-POL-004`

The Task Cancellation Policy MUST evaluate:

* Task state
* active Workflow
* active Executions
* external side effects
* cancellation support
* compensation
* approval
* unknown external state
* Human authority

## 49.2 Decisions

* CancelImmediately
* BeginCancellation
* AwaitExecutionCancellation
* AwaitExternalVerification
* CompensationRequired
* HumanReviewRequired
* CancellationDenied

---

# 50. Task Relationship Policy

## 50.1 Requirement ID

`SPEC-0410-POL-005`

The policy MUST evaluate:

* self-reference
* project scope
* cycle
* inverse consistency
* relationship type
* source authority
* target lifecycle
* security boundary

---

# 51. Task Authorization Policy

## 51.1 Requirement ID

`SPEC-0410-POL-006`

Authorization decisions MUST consider:

* actor identity
* project role
* Task owner
* operation
* classification
* approval
* delegation
* protected state
* organization policy

Default behavior MUST be deny when required facts are missing.

---

# 52. Task Repository Port

## 52.1 Requirement ID

`SPEC-0410-REP-001`

The logical Task Repository MUST support:

* create Task
* load Task by ID
* save Task with expected version
* query existence
* load archived Task
* load Task transition history
* coordinate outbox persistence
* preserve classification
* preserve tombstone where required

---

# 53. Task Repository Load Contract

Possible outcomes:

* Found
* NotFound
* Archived
* DeletedTombstone
* AccessDenied
* StorageUnavailable
* CorruptedState

A partial or corrupted Task MUST NOT be returned as valid.

---

# 54. Task Repository Save Contract

Save input MUST include:

* Task Aggregate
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

Task state and outbox records MUST be atomic where publication is required.

---

# 55. Task Query Contracts

Baseline Task queries include:

* GetTask
* GetTaskState
* GetTaskDetails
* GetTaskHistory
* GetTaskConstraints
* GetTaskAcceptanceCriteria
* GetTaskRelationships
* GetTaskChildren
* GetTaskParent
* GetTaskBlockingInformation
* GetTaskInputRequirements
* GetTaskApprovalRequirements
* GetTaskCompletionEvidence
* GetTasksByState
* GetTasksByOwner
* GetTasksByPriority
* GetTasksByClassification
* GetTasksAwaitingInput
* GetTasksAwaitingApproval
* GetBlockedTasks
* GetActiveTasks
* GetArchivedTasks

---

# 56. GetTask Query Contract

## 56.1 Requirement ID

`SPEC-0410-QRY-001`

## 56.2 Inputs

* Task ID
* requester
* projection preference
* include-history flag
* include-archived flag

## 56.3 Result

The query MAY return:

* Task ID
* title
* intent
* outcome
* state
* version
* priority
* owner
* classification
* constraints summary
* acceptance criteria summary
* relationship summary
* blocking summary
* input summary
* approval summary
* completion summary
* freshness metadata

## 56.4 Consistency

Authoritative Task state SHOULD use transactionally current Aggregate state.

Derived timelines MAY be eventually consistent and MUST report freshness.

---

# 57. SearchTasks Query Contract

## 57.1 Requirement ID

`SPEC-0410-QRY-002`

Search MUST support bounded filters such as:

* project
* state
* owner
* priority
* classification
* parent
* relationship
* created range
* updated range
* text query

Search MUST provide:

* stable ordering
* bounded page size
* continuation token
* authorization filtering
* classification filtering
* freshness observation

---

# 58. GetTaskHistory Query Contract

## 58.1 Requirement ID

`SPEC-0410-QRY-003`

History MUST include:

* transition
* occurred timestamp
* actor
* reason
* source version
* related Event ID
* correlation ID
* classification-safe summary

History MUST NOT expose secret values or unrestricted provider diagnostics.

---

# 59. Task Event Contracts

The Task Specification defines the following Domain Event family:

* TaskCreated
* TaskReadinessValidated
* TaskReadinessValidationFailed
* TaskMarkedReady
* TaskActivated
* TaskAmended
* TaskPriorityChanged
* TaskOwnerChanged
* TaskClassificationChanged
* TaskConstraintAdded
* TaskConstraintRemoved
* AcceptanceCriterionAdded
* AcceptanceCriterionUpdated
* AcceptanceCriterionRemoved
* TaskRelationshipAdded
* TaskRelationshipRemoved
* TaskDecomposed
* TaskAwaitingInput
* TaskInputRecorded
* TaskAwaitingApproval
* TaskApprovalObserved
* TaskBlocked
* TaskUnblocked
* TaskSuspended
* TaskResumed
* TaskCancellationRequested
* TaskCancelled
* TaskFailed
* TaskCompleted
* TaskReopened
* TaskArchived
* TaskRestored

Event names MUST preserve past-fact semantics.

---

# 60. Task Event Envelope

Every Task Event MUST include:

* Event ID
* Event Type
* Event schema version
* Task ID
* Task version
* project ID
* occurred timestamp
* actor or component identity
* correlation ID
* causation ID where known
* classification
* payload

Secret values MUST NOT be included.

---

# 61. TaskCreated Event Contract

The payload SHOULD include:

* Task ID
* title
* project scope
* initial state
* priority
* owner reference
* classification
* parent Task reference
* creator
* created timestamp

The payload SHOULD NOT include full large descriptions when an Artifact reference is more appropriate.

---

# 62. TaskMarkedReady Event Contract

The payload SHOULD include:

* Task ID
* readiness decision reference
* readiness policy version
* resulting state
* validation timestamp

---

# 63. TaskActivated Event Contract

The payload SHOULD include:

* Task ID
* activated timestamp
* owner
* priority
* classification
* activation source
* Task version

Subscribers MAY request planning or Context construction through separate authorized commands.

---

# 64. TaskAmended Event Contract

The payload SHOULD include:

* Task ID
* amendment type
* changed-field summary
* reason
* actor
* prior-value reference where required
* new-value reference
* readiness reevaluation flag
* Workflow impact flag

Sensitive full values SHOULD be referenced rather than embedded.

---

# 65. TaskBlocked Event Contract

The payload SHOULD include:

* Task ID
* block ID
* block category
* reason summary
* source reference
* severity
* blocking flag
* observed timestamp

---

# 66. TaskCancellationRequested Event Contract

The payload SHOULD include:

* Task ID
* cancellation reason
* requested by
* propagation policy
* active Workflow references
* requested timestamp

The Event does not itself authorize subscribers to bypass cancellation policy.

---

# 67. TaskCompleted Event Contract

The payload SHOULD include:

* Task ID
* completion outcome reference
* acceptance summary
* evidence references
* accepted Workflow ID where applicable
* Human acceptance reference where applicable
* completed timestamp
* completion policy version

---

# 68. Task Idempotency Contract

The following commands MUST support idempotency:

* CreateTask
* AmendTask
* DecomposeTask
* RequestTaskCancellation
* CompleteTask where external callers may retry
* ReopenTask where retryable
* ArchiveTask where retryable

The implementation MUST preserve:

* idempotency key
* command type
* Task ID
* payload hash
* result
* completion state
* retention metadata

---

# 69. Idempotency Conflict

If the same idempotency key is used with materially different payload:

* no Task mutation occurs
* `TaskIdempotencyConflict` is returned
* the prior command reference MAY be returned
* audit MAY be required for suspicious repeated conflicts

---

# 70. Task Concurrency Scenarios

The implementation MUST safely handle:

* two callers marking the same Task Ready
* completion racing with cancellation
* blocking racing with completion
* amendment racing with Workflow completion
* classification change racing with retrieval
* owner change racing with authorization
* reopen racing with archival
* duplicate decomposition
* relationship changes racing across two Tasks
* input recording racing with cancellation

---

# 71. Completion and Cancellation Race

If Task completion and cancellation race:

* optimistic concurrency MUST prevent silent dual terminal states
* the first accepted transition wins
* the losing command MUST re-evaluate current state
* policy MAY require Human review when external side effects are uncertain
* history MUST preserve both requests where audit requires

---

# 72. Relationship Transaction Boundaries

A relationship involving two Tasks may require coordination across two Aggregates.

The implementation MUST:

* validate both identities
* prevent cycles
* preserve inverse semantics
* avoid partial relationship visibility where possible
* use a process or Saga when one local transaction cannot cover both Aggregates
* reconcile partial failure
* emit explicit Events

---

# 73. Task Timeout Contract

Task-level timeout MAY apply to:

* waiting for input
* waiting for approval
* blocked duration
* suspension duration
* cancellation completion
* review deadline

Timeout behavior MUST be policy-driven.

Timeout MUST NOT automatically imply Task failure unless policy explicitly defines it.

---

# 74. Awaiting Input Timeout

When an input deadline expires, policy MAY decide:

* remain AwaitingInput
* notify Human
* Block Task
* Fail Task
* cancel Task
* escalate governance review

The decision and reason MUST be recorded.

---

# 75. Awaiting Approval Timeout

When approval expires or is not received:

* the Task MUST NOT infer approval
* protected action MUST remain prohibited
* Task MAY remain AwaitingApproval
* Task MAY become Blocked
* Task MAY fail or cancel under policy
* audit MUST preserve the expiration observation

---

# 76. Task Cancellation Propagation

The Task Application Service MAY coordinate cancellation to:

* Planning
* Workflow
* Execution
* reasoning
* external integration

Each target component MUST receive an authorized command.

Task cancellation Event delivery alone MUST NOT replace target cancellation commands.

---

# 77. Task Security Requirements

Task operations MUST enforce:

* authenticated identity where required
* project scope
* owner and role authorization
* classification
* approval
* least privilege
* secret exclusion
* audit
* immutable history
* safe errors

---

# 78. Task Classification Requirements

Task classification MUST propagate to:

* Task Events
* Task read models
* Task Artifacts
* Context requests
* Workflow planning requests
* audit records
* Knowledge Candidates derived from the Task

Derived outputs MUST NOT silently lower classification.

---

# 79. Task Privacy Requirements

Task content SHOULD minimize:

* personal data
* unrestricted conversation history
* raw credentials
* private desktop content
* unnecessary full source files
* provider-specific diagnostic data

Large or sensitive content SHOULD use classified Artifact references.

---

# 80. Task Secret Requirements

A Task MUST NOT store plaintext:

* passwords
* API keys
* tokens
* private keys
* secret environment values
* unrestricted credential material

A Task MAY store a Secret Reference when required by policy.

---

# 81. Task Audit Requirements

Audit is required for:

* classification lowering
* protected Task creation
* owner override
* approval binding
* cancellation override
* completion override
* reopening a governed completed Task
* deletion or redaction
* cross-project relationship
* security constraint removal
* privileged archival restoration

---

# 82. Task Observability Requirements

Task operations SHOULD record:

* Task ID
* command identity
* actor
* current state
* target state
* expected version
* actual version
* duration
* result category
* correlation ID
* emitted Event IDs
* retry count
* authorization result

Logs MUST remain classification-safe.

---

# 83. Task Metrics

Possible Task metrics include:

* Tasks created
* Tasks marked Ready
* Tasks activated
* Tasks completed
* Tasks failed
* Tasks cancelled
* Tasks reopened
* Tasks awaiting input
* Tasks awaiting approval
* blocked duration
* completion latency
* version-conflict count
* idempotency-duplicate count

Metrics are derived and non-authoritative.

---

# 84. Task Error Model

Baseline Task errors include:

* TaskNotFound
* TaskAlreadyExists
* TaskVersionConflict
* InvalidTaskState
* InvalidTaskTransition
* TaskNotReady
* TaskBlocked
* TaskAwaitingInput
* TaskAwaitingApproval
* TaskCancellationInProgress
* TaskAlreadyCompleted
* TaskAlreadyCancelled
* TaskArchived
* TaskRelationshipInvalid
* TaskRelationshipCycle
* TaskConstraintInvalid
* AcceptanceCriterionInvalid
* TaskInputInvalid
* TaskApprovalInvalid
* TaskCompletionCriteriaUnsatisfied
* TaskCompletionEvidenceMissing
* TaskAuthorizationDenied
* TaskClassificationViolation
* TaskIdempotencyConflict
* TaskPersistenceUnavailable
* TaskInternalFailure

---

# 85. Error Mapping Requirements

Each error MUST define:

* stable error code
* safe message
* retryability
* correlation ID
* affected Task ID
* expected and actual version where safe
* field details for structural validation
* classification

Infrastructure exceptions MUST be normalized.

---

# 86. Task Read Model

A Task read model MAY include:

* Task summary
* Task details
* Task timeline
* Task hierarchy
* Task dependency graph
* blocked Task view
* approval waiting view
* input waiting view
* completion evidence view
* archived Task view

Read models MUST report freshness when eventually consistent.

---

# 87. Task Hierarchy Projection

The hierarchy projection MUST:

* preserve parent and child identity
* detect cycle defects
* indicate archived children
* preserve project scope
* indicate relationship freshness
* remain non-authoritative

---

# 88. Task Dependency Projection

The dependency projection SHOULD expose:

* dependency Task IDs
* dependency states
* blocking relationships
* unresolved cycles
* readiness impact
* last updated Event position

---

# 89. Task Persistence Requirements

Persistence MUST preserve:

* identity
* state
* version
* title
* intent
* outcome
* scope
* priority
* owner
* classification
* constraints
* acceptance criteria
* relationships
* input requirements
* approval references
* blocks
* cancellation
* completion evidence
* failure
* history
* timestamps
* correlation references

---

# 90. Task Transition History

Transition history MUST preserve:

* prior state
* resulting state
* command identity
* actor
* reason
* occurred timestamp
* Task version
* Event ID
* correlation ID

History MUST be immutable except governed redaction.

---

# 91. Task Outbox Requirements

Every Task state mutation producing an Integration Event MUST persist:

* Task state
* Task version
* Domain Event
* outbox record

within one local transaction.

Publication failure MUST NOT roll back a committed Task state.

---

# 92. Task Inbox Requirements

Subscribers reacting to Task Events MUST:

* use durable Event deduplication
* validate schema
* validate classification
* validate project scope
* process idempotently
* issue authorized commands
* preserve correlation and causation

---

# 93. Task Integration Boundaries

Task integrates with:

* Context Manager
* Planner
* Workflow Engine
* Approval subsystem
* Knowledge Manager
* Event subsystem
* identity and authorization
* Artifact Store

Task MUST NOT directly invoke:

* Tool
* model provider
* Workflow Step execution
* external build system
* Git provider

---

# 94. Task and Context Contract

Task MAY request Context preparation through an Application Service or Event reaction.

The request SHOULD include:

* Task ID
* Task version
* intent
* outcome
* scope
* constraints
* classification
* acceptance criteria
* correlation

Context output MUST remain a separate Context Package.

---

# 95. Task and Planning Contract

Planning input SHOULD include:

* Task identity
* immutable Task snapshot reference
* Task version
* intent
* outcome
* constraints
* acceptance criteria
* classification
* Context Package reference

A Plan based on an outdated Task version MUST be considered stale.

---

# 96. Task and Workflow Contract

A Workflow MAY reference:

* Task ID
* Task version used for planning
* Plan ID
* approval references

Task does not own Workflow state.

Task completion MAY require an accepted Workflow outcome but MUST validate current Task criteria independently.

---

# 97. Task and Knowledge Contract

A completed or failed Task MAY produce Knowledge Candidates.

The Candidate MUST preserve:

* Task ID
* Task version
* evidence
* provenance
* classification
* Human or AI derivation
* outcome

Task completion does not automatically publish Knowledge.

---

# 98. Task and Event Contract

Task Events MUST follow `0370-EventModel.md` and `0470-EventSpecification.md` when available.

Until `0470` exists, this document and `0370-EventModel.md` define Task Event requirements.

---

# 99. Acceptance Criteria

The Task implementation MUST satisfy the following baseline acceptance criteria.

1. A valid Task can be created in Draft.
2. Duplicate CreateTask with the same idempotency key returns the prior result.
3. Conflicting duplicate payload is rejected.
4. Draft Task cannot activate without readiness.
5. Ready Task can activate.
6. Invalid transition is rejected.
7. Task version increments on every mutation.
8. Stale expected version is rejected.
9. Task constraints are preserved.
10. Acceptance criteria are versioned.
11. relationship cycles are rejected.
12. cross-project relationships require authorization.
13. Task can wait for input.
14. valid input resolves the requirement.
15. Task can wait for approval.
16. expired approval is rejected.
17. Task can become Blocked.
18. unresolved block prevents completion where policy requires.
19. Task can be suspended and resumed.
20. cancellation intent is durable.
21. cancellation does not silently imply external rollback.
22. completion requires mandatory criteria.
23. completion requires evidence.
24. unknown external state can block completion.
25. completed Task can be reopened explicitly.
26. reopened Task preserves prior completion history.
27. Task can be archived.
28. archived Task is excluded from normal retrieval.
29. classification is enforced.
30. secrets are excluded.
31. state and outbox are atomic.
32. Task Events are immutable.
33. audit is recorded for privileged operations.
34. Task does not directly invoke Tools.
35. Task does not own Workflow state.

---

# 100. Core Acceptance Scenarios

## 100.1 Create Task

Given an authorized Human and a valid Task request
When CreateTask is executed
Then a Draft Task is persisted
And TaskCreated is stored in the outbox
And the Task version is initialized.

## 100.2 Duplicate Create

Given a previously completed CreateTask command
When the same idempotency key and payload are submitted
Then the prior result is returned
And no second Task is created.

## 100.3 Readiness Failure

Given a Draft Task without mandatory acceptance criteria
When readiness is validated
Then the decision is MissingAcceptanceCriteria
And the Task does not become Ready.

## 100.4 Version Conflict

Given Task version 7
And a command expecting version 6
When the command is executed
Then TaskVersionConflict is returned
And no mutation occurs.

## 100.5 Completion

Given an Active Task
And all mandatory acceptance criteria are satisfied
And required evidence exists
And no critical block or unknown state exists
When CompleteTask is executed
Then the Task becomes Completed
And TaskCompleted is emitted.

## 100.6 Cancellation Race

Given an Active Task
When cancellation and completion are submitted concurrently
Then at most one terminal transition is accepted
And the losing command receives a state or version conflict.

---

# 101. Domain Test Requirements

Domain tests MUST cover:

* Task creation
* invalid creation
* readiness decisions
* Ready transition
* activation
* amendments
* priority
* owner
* classification
* constraints
* criteria
* relationships
* cycle detection
* decomposition
* input waiting
* input recording
* approval waiting
* approval observation
* blocking
* unblocking
* suspension
* resume
* cancellation
* failure
* completion
* reopening
* archival
* restoration
* version conflicts
* invalid transitions

---

# 102. Application Service Test Requirements

Application Service tests MUST cover:

* authorization before mutation
* Aggregate load
* Domain command invocation
* Repository save
* outbox atomicity
* idempotency
* error normalization
* audit creation
* correlation preservation
* cancellation propagation coordination
* relationship Saga behavior

---

# 103. Persistence Test Requirements

Persistence tests MUST cover:

* Task round trip
* version round trip
* constraints
* acceptance criteria
* relationships
* blocks
* input requirements
* approval references
* cancellation
* completion evidence
* transition history
* archival
* tombstone
* version conflict
* transaction rollback
* outbox atomicity

---

# 104. Security Test Requirements

Security tests MUST cover:

* unauthorized Task creation
* unauthorized owner change
* classification lowering denial
* cross-project relationship denial
* security constraint removal denial
* secret-bearing request rejection
* restricted query denial
* approval binding validation
* privileged completion override audit
* archived restricted Task access

---

# 105. Concurrency Test Requirements

Concurrency tests MUST cover:

* concurrent Ready transition
* concurrent activation
* completion versus cancellation
* amendment versus completion
* owner change versus authorization
* duplicate decomposition
* relationship update race
* archive versus reopen
* input record versus cancel
* stale read-model update

---

# 106. Idempotency Test Requirements

Idempotency tests MUST cover:

* duplicate CreateTask
* duplicate amendment
* duplicate decomposition
* duplicate cancellation request
* duplicate completion
* conflicting payload
* incomplete prior command
* expired idempotency record behavior

---

# 107. Event Test Requirements

Event tests MUST verify:

* Event ID uniqueness
* Task ID
* Task version
* schema version
* occurred timestamp
* correlation
* causation
* classification
* payload minimization
* secret exclusion
* outbox persistence
* duplicate delivery safety

---

# 108. Recovery Test Requirements

Recovery tests MUST cover:

* restart after Task state commit before Event publication
* duplicate command after client timeout
* relationship Saga partial failure
* cancellation propagation failure
* approval service unavailable
* read model lag
* outbox retry
* corrupted Task state detection
* archived Task restoration failure

---

# 109. Architecture Tests

Architecture tests MUST verify:

* Task Domain does not reference Tool SDKs
* Task Domain does not reference model provider SDKs
* Task does not mutate Workflow Aggregate
* Task does not mutate Execution Aggregate
* Task Event does not grant permission
* Repository interfaces remain provider-neutral
* security and classification are explicit
* public implementation dependencies respect Layer Architecture

---

# 110. Compatibility Requirements

Compatibility applies to:

* Task states
* command semantics
* query semantics
* Event schemas
* relationship types
* constraint types
* acceptance criterion semantics
* error codes
* policy decisions
* read-model fields

Changed semantic meaning is breaking.

---

# 111. Migration Requirements

Task migration MUST preserve:

* Task ID
* state
* version
* owner
* priority
* classification
* constraints
* acceptance criteria
* relationships
* parent and child references
* input requirements
* approval references
* blocks
* cancellation
* completion
* failure
* transition history
* Event references

Migration MUST detect invalid state combinations.

---

# 112. Initial Implementation Baseline

The initial implementation SHOULD provide:

* Task Aggregate
* Task Application Service
* Task Repository Port
* CreateTask
* ValidateTaskReadiness
* MarkTaskReady
* ActivateTask
* AmendTask
* priority and owner changes
* classification
* constraints
* acceptance criteria
* relationships
* decomposition
* input waiting
* approval waiting
* blocking
* suspension
* cancellation
* failure
* completion
* reopening
* archival
* Task queries
* Task Events
* optimistic concurrency
* idempotency
* outbox
* authorization
* audit
* unit and contract tests

---

# 113. Future Evolution

Future Task Specification capabilities MAY include:

* Task templates
* organization-level Task types
* Task SLA policies
* richer estimation
* Task dependency optimization
* multi-project Task coordination
* Task quality scoring
* automatic readiness assistance
* policy-driven decomposition review
* federated external work-item synchronization
* Task portfolio views

Future additions MUST preserve Task identity, Human authority, optimistic concurrency, and Domain ownership.

---

# 114. Out of Scope

This Specification does not select:

* database technology
* ORM
* Event Bus
* API transport
* UI framework
* exact C# type names
* exact Task ID representation
* exact timeout values
* exact retry count
* exact page size
* exact priority enum representation
* exact audit storage
* exact identity provider

---

# 115. Downstream Traceability

This document will be referenced by:

* Task API Specification
* Task implementation
* Task Application Service
* Task Repository implementation
* Task read models
* Task Event contracts
* Task authorization tests
* Task persistence tests
* Task integration tests
* Task-related ADRs

---

# 116. References

* `AGENTS.md`
* `Agent09_Custom_GPT_Handoff.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* Architecture document set

---

# 117. Final Principle

A Task is the authoritative representation of engineering intent.

Its Specification must ensure that intent is:

* explicit
* classified
* governed
* versioned
* testable
* traceable
* safely transitioned
* never silently overwritten
* never completed without evidence
* never delegated beyond Human authority
