# 0310-TaskModel.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| ------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Task Model                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| Document ID  | DOM-0310                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| Version      | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| Owner        | Agent09 Domain Team                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md`, `docs/02-architecture/0270-DeploymentArchitecture.md`, `docs/02-architecture/0280-ExtensionArchitecture.md`, `docs/02-architecture/0290-SecurityArchitecture.md`, `docs/03-Domain/0300-DomainOverview.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |

---

# 1. Purpose

This document defines the Agent09 Task Domain model.

It establishes:

* The Task Aggregate
* Task identity
* Task intent
* Task states
* Task lifecycle
* Task relationships
* Task constraints
* acceptance criteria
* priority
* classification
* ownership
* Human authority
* Task commands
* Task queries
* Task Domain Events
* state transitions
* cancellation
* completion
* failure
* reopening
* suspension
* dependency handling
* Task decomposition
* Task hierarchy
* Task versioning
* concurrency
* authorization
* audit
* retention
* deletion
* recovery
* invariants

The Task Model is the authoritative Domain definition of durable Human intent within Agent09.

---

# 2. Scope

This document covers:

* Task creation
* Task activation
* Task modification
* Task decomposition
* parent and child Tasks
* Task dependencies
* Task priority
* Task constraints
* acceptance criteria
* Human requester
* Task owner
* project association
* Task classification
* Task state
* Task cancellation
* Task suspension
* Task failure
* Task completion
* Task reopening
* Task archival
* Task transition history
* Task links to Context Packages
* Task links to Reasoning Operations
* Task links to Plans
* Task links to Workflows
* Task links to Artifacts
* Task links to Knowledge

This document does not define:

* Workflow Step execution details
* Execution Attempt rules
* Tool Invocation rules
* AI provider internals
* Context ranking algorithms
* persistence schema
* API payloads
* UI design
* exact identifier format
* exact storage technology
* exact retry implementation
* exact authorization framework

Those details belong to other Domain, Specification, API, Development, and ADR documents.

---

# 3. Task Domain Intent

A Task represents durable Human intent.

A Task is not merely:

* a prompt
* a chat message
* a Tool call
* a Workflow
* a command
* a code change
* a model response
* an issue record
* a temporary note

A Task preserves the reason work exists.

It provides the stable Domain identity linking:

* Human request
* Context
* reasoning
* planning
* approval
* Workflow
* Execution
* Tool Invocation
* artifacts
* results
* Memory
* Knowledge
* audit

---

# 4. Task Definition

A Task is a durable Aggregate representing:

* a requested engineering outcome
* the original Human intent
* the scope of authorized work
* applicable constraints
* acceptance criteria
* project context
* lifecycle state
* relationships to related work
* evidence of completion or failure

A Task remains authoritative for intent even when:

* wording is summarized
* a Plan is replaced
* a Workflow fails
* reasoning is retried
* a Tool changes
* a provider changes
* the Task is decomposed
* implementation moves between hosts

---

# 5. Task Aggregate

## 5.1 Aggregate Root

`Task`

## 5.2 Aggregate Members

The Task Aggregate may contain:

* Task Intent
* Task Constraint
* Acceptance Criterion
* Task Relationship
* Task Assignment
* Task Label
* Task Transition
* Task Decision
* Task Outcome
* Task Reference

## 5.3 Aggregate Boundary

The Task Aggregate owns:

* Task identity
* original intent
* current Task state
* current priority
* Task relationships
* Task constraints
* acceptance criteria
* classification
* requester
* owner
* cancellation intent
* suspension reason
* completion outcome
* failure outcome
* reopening history
* Task version

The Task Aggregate does not own:

* Context Package content
* Reasoning state
* Plan content
* Workflow state
* Execution state
* Tool state
* Knowledge state
* Artifact content
* external-system state

It stores references to those objects.

---

# 6. Task Aggregate Responsibilities

The Task Aggregate is responsible for:

1. Preserving original Human intent.
2. Enforcing valid Task state transitions.
3. Maintaining Task priority.
4. Maintaining Task constraints.
5. Maintaining acceptance criteria.
6. Maintaining parent and child relationships.
7. Preventing Task relationship cycles.
8. Maintaining Task dependency references.
9. Recording cancellation intent.
10. Recording suspension reason.
11. Recording failure outcome.
12. Recording completion outcome.
13. Governing reopening.
14. Preserving transition history.
15. Preserving actor and causation.
16. Preserving project scope.
17. Preserving classification.
18. Preserving version.
19. Producing Task Domain Events.
20. Rejecting stale mutations.

---

# 7. Task Identity

## 7.1 Task ID

Every Task has one stable Task ID.

The Task ID:

* is assigned once
* does not change
* is opaque
* is unique within Agent09 scope
* is safe for correlation
* is independent of database technology
* remains valid after archival
* remains valid after reopening
* remains valid after decomposition

## 7.2 External References

A Task may reference:

* GitHub issue
* Pull Request
* repository path
* commit
* branch
* external ticket
* document
* Human conversation
* MCP request
* API request

An external reference does not replace the Task ID.

## 7.3 Parent and Child Identity

A child Task receives its own Task ID.

It does not reuse the parent Task ID.

---

# 8. Task Intent

## 8.1 Original Intent

Original intent is the Human-provided description of the desired outcome.

It must be preserved after Task creation.

## 8.2 Normalized Intent

Agent09 may derive a normalized representation containing:

* title
* objective
* scope
* expected outcome
* constraints
* acceptance criteria
* assumptions
* risk indicators

Normalized intent does not replace original intent.

## 8.3 Intent Rules

* Original intent is immutable.
* Clarifications are appended.
* Corrections are represented as amendments.
* Material scope change may require a new Task or explicit Task revision.
* AI summary is marked as derived.
* Human-approved revision is traceable.
* intent does not grant execution permission by itself.

---

# 9. Task Title

A Task Title is a concise Human-readable summary.

Rules:

* nonempty
* bounded length
* free of secret values
* changeable before terminal state
* historical changes preserved where relevant
* not used as unique identity

---

# 10. Task Objective

A Task Objective describes the intended engineering outcome.

Examples:

* define a Domain model
* fix a build failure
* add a Tool extension
* verify a presentation slide
* update architecture documentation
* prepare a Git commit
* inspect repository state

The objective should describe the outcome, not merely the Tool action.

---

# 11. Task Description

The Task Description may include:

* background
* current problem
* expected result
* affected repository
* affected files
* known constraints
* assumptions
* references
* expected validation
* Human preferences

The description may evolve through explicit amendments.

---

# 12. Task State

The Task State represents the current lifecycle position of the Task.

The baseline Task states are:

| State              | Meaning                                                 |
| ------------------ | ------------------------------------------------------- |
| `Draft`            | Task exists but is not ready for active processing      |
| `Ready`            | Task is valid and eligible for activation               |
| `Active`           | Task is being reasoned about, planned, or executed      |
| `AwaitingInput`    | Human clarification or required input is needed         |
| `AwaitingApproval` | Required Human or policy approval is pending            |
| `Blocked`          | Work cannot continue because of a known blocker         |
| `Suspended`        | Work was intentionally paused                           |
| `Cancelling`       | Cancellation has been requested and is propagating      |
| `Cancelled`        | Task ended by cancellation                              |
| `Failed`           | Task ended without satisfying the objective             |
| `Completed`        | Task outcome satisfies completion policy                |
| `Archived`         | Terminal Task is retained but removed from active views |

---

# 13. Task State Categories

## 13.1 Pre-Active States

* `Draft`
* `Ready`

## 13.2 Active States

* `Active`
* `AwaitingInput`
* `AwaitingApproval`
* `Blocked`
* `Suspended`
* `Cancelling`

## 13.3 Terminal States

* `Cancelled`
* `Failed`
* `Completed`

## 13.4 Retention State

* `Archived`

`Archived` does not erase the terminal outcome.

---

# 14. Task Lifecycle Overview

```text id="task001"
Draft
  |
  v
Ready
  |
  v
Active
  |
  +--> AwaitingInput
  |        |
  |        +--> Active
  |        +--> Cancelling
  |
  +--> AwaitingApproval
  |        |
  |        +--> Active
  |        +--> Blocked
  |        +--> Cancelling
  |
  +--> Blocked
  |        |
  |        +--> Active
  |        +--> Suspended
  |        +--> Cancelling
  |
  +--> Suspended
  |        |
  |        +--> Active
  |        +--> Cancelling
  |
  +--> Cancelling
  |        |
  |        +--> Cancelled
  |        +--> Failed
  |
  +--> Completed
  +--> Failed
  +--> Cancelled

Completed, Failed, or Cancelled
  |
  +--> Archived
  |
  +--> Ready through explicit reopening policy
```

---

# 15. Draft State

A Task in `Draft`:

* has identity
* preserves original intent
* may be incomplete
* may lack acceptance criteria
* may lack project association
* is not eligible for execution
* may be edited
* may be discarded according to policy

## 15.1 Draft Entry

A Task enters `Draft` when created without sufficient readiness data.

## 15.2 Draft Exit

A Task may leave `Draft` when validation confirms it is ready.

## 15.3 Draft Invariants

* no Workflow may start.
* no privileged Tool execution may occur.
* original intent remains preserved.
* readiness deficiencies are explicit.

---

# 16. Ready State

A Task in `Ready`:

* has sufficient intent
* has required project scope
* has valid classification
* has required constraints
* is eligible for activation
* has no active Workflow yet unless reopening policy permits

## 16.1 Ready Invariants

* Task validation has passed.
* required requester identity exists.
* project scope is valid.
* state is not terminal.
* no unresolved creation error exists.

---

# 17. Active State

A Task in `Active` may be undergoing:

* Context building
* reasoning
* planning
* Workflow execution
* recovery
* validation
* result acceptance

## 17.1 Active Invariants

* Task has a valid objective.
* Task is not terminal.
* cancellation has not completed.
* active operations remain correlated.
* privileged operations require authorization and approval.

---

# 18. AwaitingInput State

A Task enters `AwaitingInput` when Human information is required.

Examples:

* missing repository
* ambiguous target
* unclear acceptance criteria
* conflicting requirements
* unavailable credential decision
* unresolved scope

## 18.1 AwaitingInput Invariants

* required question or missing input is recorded.
* active unsafe work is not dispatched.
* optional unrelated work may continue only if policy permits.
* timeout policy may apply.
* Human response does not bypass validation.

---

# 19. AwaitingApproval State

A Task enters `AwaitingApproval` when continued work requires approval.

Examples:

* protected branch write
* Frontier disclosure
* file overwrite
* destructive action
* privileged Tool invocation
* material Plan approval
* Knowledge approval

## 19.1 AwaitingApproval Invariants

* approval request exists.
* requested scope is explicit.
* approval target is explicit.
* the Task does not perform the gated action before approval.
* approval expiration is honored.
* materially changed scope invalidates the approval.

---

# 20. Blocked State

A Task enters `Blocked` when a known condition prevents progress.

Examples:

* required Tool unavailable
* required provider unavailable
* required dependency incomplete
* required repository missing
* policy conflict
* unsupported platform
* required Human decision unavailable
* storage failure

## 20.1 Blocked Invariants

* blocker is recorded.
* blocker classification is explicit.
* recovery or unblock condition is recorded where known.
* blocked Task is not reported as failed unless policy declares terminal failure.
* active unsafe execution stops or suspends.

---

# 21. Suspended State

A Task enters `Suspended` when processing is intentionally paused.

Reasons may include:

* Human pause
* maintenance
* resource policy
* scheduled delay
* security review
* uncertain external state
* dependency wait
* environment shutdown

## 21.1 Suspended Invariants

* suspension reason is recorded.
* active operations are safely paused, cancelled, or classified.
* resumption condition is explicit where possible.
* suspension is not terminal.
* elapsed duration may affect approval validity.

---

# 22. Cancelling State

A Task enters `Cancelling` when cancellation is requested but related operations are still stopping.

## 22.1 Cancelling Responsibilities

* stop new work
* propagate cancellation
* wait for active operations where safe
* preserve unknown external state
* collect cancellation evidence
* determine final cancellation outcome

## 22.2 Cancelling Invariants

* no new unrelated Workflow Step is dispatched.
* cancellation intent is durable.
* active non-cancellable operations remain visible.
* cancellation is not reported complete prematurely.
* cancellation may result in `Failed` if cleanup fails materially according to policy.

---

# 23. Cancelled State

A Task enters `Cancelled` when cancellation has completed according to policy.

## 23.1 Cancelled Invariants

* Task objective is not reported as completed.
* cancellation actor and reason are preserved.
* related active work is terminal, suspended, or classified unknown.
* new work cannot begin without reopening.
* cancellation is terminal.

---

# 24. Failed State

A Task enters `Failed` when:

* the objective cannot be satisfied
* retries are exhausted
* recovery is not possible
* policy rejects continued work
* required result is invalid
* a critical dependency permanently fails
* Human chooses failure disposition

## 24.1 Failed Invariants

* failure reason is recorded.
* failure category is recorded.
* evidence is referenced.
* failed Task is terminal.
* failure is distinct from cancellation.
* failure is distinct from approval rejection unless policy maps it explicitly.
* retry requires reopening or a new Task.

---

# 25. Completed State

A Task enters `Completed` when completion policy confirms that the desired outcome has been achieved.

## 25.1 Completion Evidence

Completion evidence may include:

* accepted Workflow result
* successful build
* passing tests
* expected artifact
* verified Git commit
* verified remote push
* Human acceptance
* approved document
* validated screenshot comparison
* accepted Knowledge result

## 25.2 Completed Invariants

* required acceptance criteria are satisfied or explicitly waived.
* required evidence exists.
* required approvals are valid.
* no unresolved required Workflow Step remains.
* unknown external state does not remain for required work.
* completion actor or policy is recorded.
* completed Task is terminal.

---

# 26. Archived State

A terminal Task may enter `Archived`.

Archival:

* removes Task from normal active views
* preserves terminal outcome
* preserves history
* preserves references
* preserves audit
* does not imply deletion

## 26.1 Archived Invariants

* only terminal Task may be archived.
* original terminal state is preserved.
* archived Task cannot be modified except through explicit restoration or metadata policy.
* archival is auditable where required.

---

# 27. Task Transition Matrix

| From             | To               | Allowed                      |
| ---------------- | ---------------- | ---------------------------- |
| Draft            | Ready            | Yes                          |
| Draft            | Cancelled        | Yes                          |
| Ready            | Active           | Yes                          |
| Ready            | Cancelled        | Yes                          |
| Active           | AwaitingInput    | Yes                          |
| Active           | AwaitingApproval | Yes                          |
| Active           | Blocked          | Yes                          |
| Active           | Suspended        | Yes                          |
| Active           | Cancelling       | Yes                          |
| Active           | Failed           | Yes                          |
| Active           | Completed        | Yes                          |
| AwaitingInput    | Active           | Yes                          |
| AwaitingInput    | Blocked          | Yes                          |
| AwaitingInput    | Cancelling       | Yes                          |
| AwaitingApproval | Active           | Yes                          |
| AwaitingApproval | Blocked          | Yes                          |
| AwaitingApproval | Cancelling       | Yes                          |
| Blocked          | Active           | Yes                          |
| Blocked          | Suspended        | Yes                          |
| Blocked          | Cancelling       | Yes                          |
| Blocked          | Failed           | Yes                          |
| Suspended        | Active           | Yes                          |
| Suspended        | Cancelling       | Yes                          |
| Suspended        | Failed           | Yes                          |
| Cancelling       | Cancelled        | Yes                          |
| Cancelling       | Failed           | Policy-controlled            |
| Completed        | Archived         | Yes                          |
| Failed           | Archived         | Yes                          |
| Cancelled        | Archived         | Yes                          |
| Completed        | Ready            | Reopening policy             |
| Failed           | Ready            | Reopening policy             |
| Cancelled        | Ready            | Reopening policy             |
| Archived         | Ready            | Restore and reopening policy |

All unspecified transitions are invalid.

---

# 28. Task Transition Record

Each Task transition records:

* Transition ID
* Task ID
* previous state
* new state
* actor
* reason
* timestamp
* correlation ID
* causation ID
* expected Task version
* resulting Task version
* related Workflow
* related approval
* related failure
* related evidence

Transition records are immutable.

---

# 29. Task Version

A Task has an optimistic concurrency version.

The version increments when authoritative Task state changes.

Examples:

* state transition
* priority change
* constraint change
* acceptance-criterion change
* owner change
* relationship change
* classification change
* outcome change

## 29.1 Version Rules

* stale version mutation is rejected.
* version is not reused.
* transition history includes versions.
* version is independent of document version.
* version is independent of Event schema version.

---

# 30. Task Requester

The requester identifies who created or authorized creation of the Task.

A requester may be:

* Human
* authenticated external client
* approved parent Workflow
* approved system integration

An AI model cannot be the authoritative requester.

## 30.1 Requester Rules

* requester identity is preserved.
* requester does not automatically become approver.
* requester does not automatically own all permissions.
* automated requester must identify its governing Human or policy context.

---

# 31. Task Owner

A Task may have an owner responsible for coordination or review.

The owner may be:

* Human
* team
* service role

The owner does not replace Aggregate ownership.

## 31.1 Owner Rules

* owner identity is explicit.
* ownership change is recorded.
* owner change does not modify original requester.
* owner may not grant itself restricted permission.
* owner is not automatically the approver.

---

# 32. Project Association

Each operational Task should belong to a project scope.

A project reference may define:

* project ID
* repository roots
* data boundary
* Tool permissions
* provider policy
* Knowledge scope
* Memory scope
* protected branches
* classification defaults

## 32.1 Project Rules

* cross-project access is denied by default.
* Task project does not change silently.
* project migration requires validation.
* project identity is included in authorization decisions.
* project scope is preserved in child Tasks unless explicitly overridden.

---

# 33. Task Classification

A Task has a data classification.

Possible classifications include:

* Public
* Internal
* Sensitive
* Restricted
* Audit-related

Secret is not used to classify a whole Task when it would encourage secret storage.

Secret values remain outside Task data.

## 33.1 Classification Rules

* classification is assigned at creation or readiness.
* classification may be raised.
* lowering classification requires policy and validation.
* child Task inherits parent classification by default.
* artifacts and Context may inherit Task classification.
* external disclosure evaluates Task classification.

---

# 34. Task Priority

The baseline Task priorities are:

| Priority   | Meaning                                  |
| ---------- | ---------------------------------------- |
| `Critical` | Immediate operational or security impact |
| `High`     | Important and time-sensitive             |
| `Normal`   | Standard work                            |
| `Low`      | Non-urgent                               |
| `Deferred` | Intentionally delayed                    |

## 34.1 Priority Rules

* priority does not bypass approval.
* priority does not bypass security.
* priority may influence scheduling.
* priority change is auditable where relevant.
* parent and child priorities may differ.
* Critical priority requires rationale where policy demands.

---

# 35. Task Constraints

A Task Constraint limits acceptable planning or execution.

Examples:

* use Local AI only
* do not access network
* do not modify source code
* only update one document
* do not push
* require Human approval before overwrite
* preserve exact file name
* use specific repository
* do not use a specific provider
* complete before a deadline
* use a specific platform

## 35.1 Constraint Fields

A constraint may include:

* Constraint ID
* type
* description
* source
* authority
* severity
* validation method
* active status
* timestamp

## 35.2 Constraint Rules

* constraints are explicit.
* Human constraint outranks AI suggestion.
* security policy constraint cannot be weakened by Task owner.
* contradictory constraints block readiness or execution.
* material constraint change may invalidate Plan approval.
* fulfilled constraint remains traceable.

---

# 36. Acceptance Criteria

Acceptance Criteria define observable conditions for Task completion.

Examples:

* file exists
* build succeeds
* tests pass
* documentation contains required sections
* commit exists
* remote branch contains commit
* screenshot matches baseline
* Human approves output

## 36.1 Acceptance Criterion Fields

* Criterion ID
* description
* type
* required or optional
* verification method
* evidence requirement
* state
* waiver reference
* result reference

## 36.2 Criterion States

* Pending
* Satisfied
* NotSatisfied
* Waived
* NotApplicable

## 36.3 Acceptance Rules

* required criteria must be satisfied or validly waived.
* waiver requires authority.
* criterion result references evidence.
* criterion cannot be marked satisfied solely by unvalidated AI output.
* completion policy evaluates all required criteria.
* criterion changes after Plan approval may invalidate approval.

---

# 37. Task Outcome

A terminal Task has a Task Outcome.

## 37.1 Completion Outcome

May include:

* summary
* completed timestamp
* accepted Workflow
* evidence references
* artifact references
* commit references
* Human acceptance
* remaining notes

## 37.2 Failure Outcome

May include:

* failure category
* reason
* failed timestamp
* last Workflow
* attempt history reference
* blockers
* recommended recovery
* Human decision

## 37.3 Cancellation Outcome

May include:

* cancellation actor
* cancellation reason
* requested timestamp
* completed timestamp
* remaining external uncertainty
* cleanup result

---

# 38. Task Relationship Types

Task relationships may include:

* ParentOf
* ChildOf
* DependsOn
* Blocks
* RelatedTo
* Duplicates
* Supersedes
* SupersededBy
* DerivedFrom
* FollowUpTo

---

# 39. Parent and Child Tasks

A parent Task may be decomposed into child Tasks.

## 39.1 Parent Responsibilities

The parent Task may define:

* shared objective
* shared constraints
* completion policy
* shared project
* shared classification
* coordination expectations

## 39.2 Child Responsibilities

Each child Task has:

* its own identity
* its own lifecycle
* its own acceptance criteria
* its own Workflows
* its own outcome

## 39.3 Parent Completion Policy

Possible parent completion policies include:

* all required children completed
* selected children completed
* Human acceptance
* parent-specific Workflow completed
* combination of child and parent evidence

## 39.4 Child Failure Policy

A child failure may:

* fail parent
* block parent
* trigger replanning
* remain optional
* require Human review

The policy must be explicit.

---

# 40. Task Relationship Invariants

1. A Task cannot be its own parent.
2. Parent-child relationships cannot form cycles.
3. Dependency relationships cannot form invalid cycles where policy prohibits them.
4. Duplicate relationship must reference a different Task.
5. Supersession relationships are directional.
6. A Task cannot both supersede and be superseded by the same Task.
7. Deleted or inaccessible Task references are represented explicitly.
8. Relationship mutation is versioned.
9. Cross-project relationship requires authorization.
10. Child Task does not share mutable state with parent.

---

# 41. Task Decomposition

Task decomposition creates child Tasks from a parent objective.

## 41.1 Decomposition Inputs

* parent Task
* validated reasoning
* Execution Plan
* Human instruction
* project policy

## 41.2 Decomposition Rules

* child intent is explicit.
* child scope is bounded.
* inherited constraints are recorded.
* inherited classification is recorded.
* parent-child link is atomic with child creation where practical.
* child Tasks do not silently broaden parent scope.
* decomposition does not automatically activate children unless policy permits.
* decomposition history is preserved.

---

# 42. Task Dependencies

A Task may depend on another Task.

## 42.1 Dependency Conditions

A dependency may require:

* dependency completed
* dependency reached a specific state
* dependency produced an artifact
* dependency received approval
* dependency failed or completed
* Human decision

## 42.2 Dependency Rules

* unmet required dependency may block activation or execution.
* dependency state is not copied into dependent Task.
* dependency Event may trigger reevaluation.
* dependency failure handling is policy-controlled.
* dependency cycle detection occurs when relationship is created.
* external dependency references are distinguished from Agent09 Task dependencies.

---

# 43. Task Readiness

A Task is ready when required readiness rules pass.

Potential readiness requirements:

* original intent exists
* objective exists
* requester exists
* project exists
* classification exists
* constraints are valid
* required acceptance criteria exist
* required dependencies are acceptable
* no contradictory requirement exists
* authorization context exists

## 43.1 Readiness Decision

A readiness decision includes:

* Ready
* NotReady
* AwaitingInput
* Blocked
* Rejected

It includes reasons.

---

# 44. Task Activation

Task activation begins active Domain processing.

Activation may trigger:

* Context Request
* reasoning
* planning
* Workflow creation
* Human clarification
* dependency check

## 44.1 Activation Preconditions

* Task state is `Ready`.
* readiness remains valid.
* authorization passes.
* Task version matches.
* no active conflicting Task lock exists where policy applies.
* cancellation is not pending.

---

# 45. Task Modification

Allowed modifications depend on Task state.

## 45.1 Draft Modification

Broad modification is allowed.

## 45.2 Ready Modification

Intent normalization, constraints, criteria, priority, and ownership may change with validation.

## 45.3 Active Modification

Only controlled changes are allowed.

Material changes may require:

* suspension
* Plan invalidation
* approval invalidation
* replanning
* new Workflow
* new Task version

## 45.4 Terminal Modification

Terminal Task content is immutable except:

* metadata correction
* archival
* restoration
* reopening
* annotation
* external reference addition

Such changes must preserve outcome history.

---

# 46. Material Task Change

A material Task change affects:

* objective
* project
* target repository
* target branch
* protected resources
* disclosure scope
* required capabilities
* acceptance criteria
* constraints
* destructive side effects
* security classification

## 46.1 Material Change Effects

A material change may:

* invalidate active Plan
* invalidate approval
* suspend Workflow
* require new Context Package
* require new reasoning
* require new Plan version
* require Human review

---

# 47. Task Cancellation

## 47.1 Cancellation Request

A cancellation request includes:

* actor
* reason
* timestamp
* scope
* force policy where applicable
* expected cleanup

## 47.2 Cancellation Eligibility

Cancellation may be requested from:

* Draft
* Ready
* Active
* AwaitingInput
* AwaitingApproval
* Blocked
* Suspended

## 47.3 Cancellation Propagation

Cancellation may propagate to:

* Reasoning Operations
* Model Invocations
* approval waits
* Workflows
* Workflow Steps
* Executions
* Tool Invocations

Each owning component controls its own state transition.

## 47.4 Cancellation Rules

* Task does not directly mutate child Aggregate state.
* cancellation intent is published through commands or events.
* non-cancellable operations remain visible.
* unknown external state remains explicit.
* cancellation does not erase completed evidence.
* cancellation does not automatically undo external side effects.

---

# 48. Task Failure

Task failure may be initiated by:

* Workflow terminal failure
* unrecoverable planning failure
* exhausted reasoning policy
* permanent dependency failure
* security policy rejection
* Human decision
* invalid required result
* irrecoverable external uncertainty

## 48.1 Failure Acceptance

The Task Aggregate accepts failure when Task completion is no longer possible under current scope or policy.

## 48.2 Failure Evidence

Evidence may reference:

* Workflow failure
* Execution failure
* Tool failure
* approval rejection
* policy rejection
* provider failure
* missing dependency
* Human decision

---

# 49. Task Completion

Task completion is a Domain decision.

A successful Tool Invocation does not complete the Task by itself.

A successful Workflow may support completion, but Task completion policy still applies.

## 49.1 Completion Evaluation

Completion evaluates:

* required acceptance criteria
* required child Tasks
* required Workflows
* approval requirements
* artifact integrity
* external-state verification
* Human acceptance
* unresolved blockers
* unresolved unknown state

## 49.2 Completion Decision

Possible decisions:

* Complete
* NotComplete
* AwaitingEvidence
* AwaitingHumanAcceptance
* Blocked
* Invalid

---

# 50. Task Reopening

A terminal Task may be reopened only through explicit policy.

## 50.1 Reopening Reasons

* incomplete result discovered
* regression
* new evidence
* failed external verification
* Human request
* follow-up within original scope
* cancellation reversal
* archival restoration

## 50.2 Reopening Preconditions

* actor authorized
* reason recorded
* original outcome preserved
* Task version current
* project still valid
* security classification reevaluated
* prior approvals reevaluated
* prior Plan validity reevaluated

## 50.3 Reopening Effects

Reopening may:

* move Task to `Ready`
* create new Context Package
* create new Plan version
* create replacement Workflow
* preserve prior outcome as historical
* invalidate stale approval
* preserve previous evidence

## 50.4 Reopening Rule

Reopening does not erase the previous terminal transition.

---

# 51. Task Supersession

A Task may be superseded when a replacement Task better represents the required work.

## 51.1 Supersession Rules

* replacement Task identity is explicit.
* superseded Task remains readable.
* active work is cancelled or suspended according to policy.
* original intent remains preserved.
* relationship is bidirectional through references.
* supersession does not imply successful completion.
* external references may be transferred only explicitly.

---

# 52. Task Duplication

A duplicate Task references the canonical Task.

Possible disposition:

* cancel duplicate
* archive duplicate
* merge Context references
* redirect Human
* preserve duplicate request audit

Original Human intent remains preserved in the duplicate Task.

---

# 53. Task Labels

Labels provide optional classification or navigation.

Examples:

* architecture
* domain
* security
* documentation
* build
* bug
* enhancement
* urgent
* local-ai
* powerpoint

Labels are not authoritative policy unless explicitly defined as such.

---

# 54. Task Notes and Comments

Task notes may include:

* Human clarification
* reasoning summary
* operator note
* reviewer note
* recovery note
* completion note

## 54.1 Note Rules

* note author is recorded.
* note timestamp is recorded.
* AI-generated note is marked as derived.
* note does not mutate original intent.
* note cannot grant approval.
* secret values are prohibited.

---

# 55. Task References

A Task may reference:

* Context Package IDs
* Reasoning Operation IDs
* Escalation IDs
* Plan IDs
* Approval IDs
* Workflow IDs
* Execution IDs
* Artifact IDs
* Knowledge Entry IDs
* repository references
* commit references
* external issue references

References preserve correlation but not ownership.

---

# 56. Task and Context

A Task may have multiple Context Packages.

Each Context Package is built for a defined purpose.

Examples:

* initial analysis
* replanning
* recovery
* Frontier disclosure
* completion review

The Task stores references to relevant Context Packages.

The Context Manager owns Context Package state.

---

# 57. Task and Reasoning

A Task may have multiple Reasoning Operations.

Examples:

* intent clarification
* architecture analysis
* Plan generation
* failure diagnosis
* recovery analysis
* Knowledge candidate evaluation

The Task does not own Model Invocation state.

---

# 58. Task and Plan

A Task may have multiple Plan versions.

One Plan may be:

* draft
* awaiting approval
* approved
* superseded
* rejected

The Task may identify the current preferred Plan reference.

The Planner owns Plan state.

---

# 59. Task and Workflow

A Task may have multiple Workflows.

Examples:

* initial Workflow
* recovery Workflow
* replacement Workflow
* validation Workflow
* cleanup Workflow

The Task stores Workflow references and evaluates their outcomes.

The Workflow Engine owns Workflow state.

---

# 60. Task and Execution

The Task may be correlated with many Executions through Workflows.

The Task does not directly own Execution Attempts.

Task completion consumes accepted Execution evidence through Workflow results.

---

# 61. Task and Tool Invocation

Tool Invocations are linked transitively through:

```text id="task002"
Task
  |
  v
Workflow
  |
  v
Workflow Step
  |
  v
Execution
  |
  v
Execution Attempt
  |
  v
Tool Invocation
```

A Task does not directly invoke a Tool.

---

# 62. Task and Artifact

A Task may reference artifacts produced during:

* Context retrieval
* reasoning
* build
* testing
* screenshot capture
* image comparison
* documentation generation
* Git operations
* completion reporting

Required artifact existence may be part of acceptance criteria.

---

# 63. Task and Memory

Task-scoped Memory may preserve:

* recent decisions
* temporary summaries
* current blockers
* recent execution context
* Human preferences for the Task

Task Memory is non-authoritative.

It expires according to policy.

---

# 64. Task and Knowledge

A completed or failed Task may produce Knowledge Candidates.

Examples:

* validated recovery procedure
* architecture decision
* Tool usage guidance
* environment constraint
* lesson learned

The Task may reference resulting Knowledge Entries.

The Knowledge Manager owns Knowledge state.

---

# 65. Task Commands

Baseline Task commands include:

* CreateTask
* ValidateTaskReadiness
* MarkTaskReady
* ActivateTask
* AmendTask
* ChangeTaskPriority
* ChangeTaskOwner
* ChangeTaskClassification
* AddTaskConstraint
* RemoveTaskConstraint
* AddAcceptanceCriterion
* UpdateAcceptanceCriterion
* AddTaskRelationship
* RemoveTaskRelationship
* DecomposeTask
* MarkTaskAwaitingInput
* RecordTaskInput
* MarkTaskAwaitingApproval
* MarkTaskBlocked
* UnblockTask
* SuspendTask
* ResumeTask
* RequestTaskCancellation
* CompleteTaskCancellation
* FailTask
* CompleteTask
* ReopenTask
* ArchiveTask
* RestoreArchivedTask
* AddTaskReference
* AddTaskNote

---

# 66. CreateTask Command

## 66.1 Required Inputs

* requester
* original intent
* project scope or draft allowance
* classification
* correlation

## 66.2 Optional Inputs

* title
* objective
* description
* priority
* constraints
* acceptance criteria
* parent Task
* external references

## 66.3 Result

* Task created in `Draft` or `Ready`
* TaskCreated Event
* version assigned

## 66.4 Rejection Reasons

* invalid requester
* missing intent
* unauthorized project
* invalid classification
* duplicate idempotency key
* invalid parent relationship

---

# 67. ActivateTask Command

## 67.1 Preconditions

* state is `Ready`
* readiness passes
* authorization passes
* expected version matches

## 67.2 Result

* state becomes `Active`
* TaskActivated Event
* activation timestamp recorded

---

# 68. AmendTask Command

An amendment records a controlled change without replacing original intent.

## 68.1 Amendment Types

* clarification
* scope correction
* constraint addition
* acceptance criterion change
* project correction
* target correction

## 68.2 Rules

* original intent remains immutable.
* amendment author is recorded.
* materiality is evaluated.
* active Plan and approval impact is evaluated.
* stale version is rejected.

---

# 69. ChangeTaskPriority Command

## 69.1 Preconditions

* actor authorized
* Task not archived
* expected version matches
* new priority valid

## 69.2 Result

* priority updated
* history preserved
* TaskPriorityChanged Event

Priority change does not automatically reorder running Workflows unless scheduling policy permits.

---

# 70. DecomposeTask Command

## 70.1 Inputs

* parent Task
* child Task definitions
* decomposition rationale
* inheritance policy
* actor
* expected version

## 70.2 Preconditions

* parent Task is not archived
* actor authorized
* no invalid cycle
* child scopes valid

## 70.3 Result

* child Tasks created
* parent relationships created
* TaskDecomposed Event
* parent version increments

---

# 71. RequestTaskCancellation Command

## 71.1 Preconditions

* Task is cancellable
* actor authorized
* expected version matches

## 71.2 Result

* Draft or Ready may become `Cancelled` immediately
* active state becomes `Cancelling`
* TaskCancellationRequested Event
* cancellation propagation initiated by Application Service

---

# 72. CompleteTask Command

## 72.1 Preconditions

* Task is active or waiting in an eligible state
* completion policy returns Complete
* required evidence exists
* expected version matches
* authorization passes

## 72.2 Result

* state becomes `Completed`
* outcome stored
* TaskCompleted Event

---

# 73. FailTask Command

## 73.1 Preconditions

* Task is in eligible nonterminal state
* failure reason exists
* evidence or Human decision exists
* expected version matches

## 73.2 Result

* state becomes `Failed`
* failure outcome stored
* TaskFailed Event

---

# 74. ReopenTask Command

## 74.1 Preconditions

* Task is terminal or archived
* actor authorized
* reopening policy allows
* reason exists
* expected version matches

## 74.2 Result

* state becomes `Ready`
* prior outcome retained
* TaskReopened Event
* stale approvals identified
* further planning may begin

---

# 75. ArchiveTask Command

## 75.1 Preconditions

* Task is terminal
* retention policy permits archival
* actor authorized where required

## 75.2 Result

* state becomes `Archived`
* terminal outcome preserved
* TaskArchived Event

---

# 76. Task Queries

Baseline Task queries include:

* GetTask
* GetTaskState
* GetTaskHistory
* GetTaskOutcome
* SearchTasks
* GetActiveTasks
* GetBlockedTasks
* GetTasksAwaitingApproval
* GetTasksAwaitingInput
* GetTaskChildren
* GetTaskDependencies
* GetTaskReferences
* GetTaskAcceptanceCriteria
* GetTaskConstraints
* GetTaskCompletionEvidence
* GetRecoverableTasks
* GetArchivedTasks

---

# 77. Task Query Projections

Read models may include:

* Task Summary
* Task Detail
* Task Timeline
* Task Relationship Graph
* Task Progress
* Task Risk Summary
* Task Approval Summary
* Task Workflow Summary
* Task Evidence Summary

These projections may be eventually consistent.

The Task Aggregate remains authoritative.

---

# 78. Task Domain Events

Baseline Task Domain Events include:

* TaskCreated
* TaskReadinessValidated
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
* TaskRelationshipAdded
* TaskRelationshipRemoved
* TaskDecomposed
* TaskAwaitingInput
* TaskInputRecorded
* TaskAwaitingApproval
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
* TaskReferenceAdded
* TaskNoteAdded

---

# 79. Task Event Envelope

Each Task Event includes:

* Event ID
* Event type
* Event version
* Task ID
* Task version
* occurred timestamp
* actor
* correlation ID
* causation ID
* project ID
* classification
* payload

Secret values are prohibited.

---

# 80. TaskCreated Event

A `TaskCreated` Event may include:

* Task ID
* requester
* title
* project
* initial state
* priority
* classification
* parent Task reference
* creation timestamp

It should not include full sensitive original intent unless policy allows.

---

# 81. TaskCompleted Event

A `TaskCompleted` Event may include:

* Task ID
* outcome summary
* accepted Workflow reference
* evidence references
* completion timestamp
* completion actor or policy
* Task version

It does not need to include full artifact content.

---

# 82. TaskFailed Event

A `TaskFailed` Event may include:

* Task ID
* failure category
* reason summary
* evidence references
* failed Workflow reference
* failure timestamp
* Task version

Sensitive diagnostics remain referenced rather than embedded where practical.

---

# 83. Task Invariants

The following Task invariants are mandatory.

1. Task ID is stable.
2. Original Human intent is preserved.
3. Task state transitions follow the transition model.
4. terminal Task does not mutate without explicit reopening or archival policy.
5. Task relationship cycles are prohibited.
6. stale version mutation is rejected.
7. Task completion requires completion evidence.
8. unknown required external state prevents completion.
9. cancellation is distinct from failure.
10. failure is distinct from approval rejection.
11. priority does not bypass authorization.
12. AI output does not authorize Task mutation.
13. Tool output does not directly mutate Task state.
14. Task does not directly mutate Workflow state.
15. child Task has independent identity and lifecycle.
16. approval is scope-bound.
17. secrets are prohibited in normal Task data.
18. Task classification governs access and disclosure.
19. Task history is immutable.
20. Human authority remains final.

---

# 84. Task Completion Invariants

1. Required acceptance criteria are satisfied or validly waived.
2. Required child Tasks satisfy parent policy.
3. Required Workflow outcome is accepted.
4. Required artifacts exist and pass integrity checks.
5. Required external side effects are verified.
6. Required approval remains valid.
7. No required blocker remains.
8. No required unknown external state remains.
9. completion outcome is recorded.
10. completion transition is versioned.

---

# 85. Task Cancellation Invariants

1. cancellation actor is recorded.
2. cancellation reason is recorded.
3. cancellation intent is durable.
4. active owners receive cancellation request.
5. non-cancellable operations are visible.
6. external side effects are not assumed undone.
7. unknown state remains explicit.
8. cancellation does not erase evidence.
9. new active work is not dispatched.
10. final cancellation state is not reported early.

---

# 86. Task Reopening Invariants

1. prior terminal outcome is preserved.
2. reopening actor is authorized.
3. reopening reason is recorded.
4. prior approval is reevaluated.
5. prior Plan is reevaluated.
6. prior Workflow remains historical.
7. Task version increments.
8. Task returns to `Ready`, not directly to `Active`.
9. security classification is reevaluated.
10. reopening Event is emitted.

---

# 87. Task Authorization

Authorization may be required for:

* Task creation
* project assignment
* owner change
* classification lowering
* constraint removal
* acceptance-criterion waiver
* cancellation
* completion
* failure disposition
* reopening
* archival
* cross-project relationship
* privileged external reference

---

# 88. Task Approval Relationships

Task-level approval may reference:

* Plan approval
* Frontier disclosure approval
* protected branch approval
* destructive action approval
* Knowledge approval
* overwrite approval

The Task may enter `AwaitingApproval`, but the Approval Aggregate owns the approval state.

---

# 89. Task Security

Security controls include:

* authenticated requester
* project authorization
* classification
* secret exclusion
* approval binding
* immutable history
* version concurrency
* audit
* access-controlled queries
* scoped relationships

---

# 90. Task Privacy

Task data may contain Human conversation or project-sensitive context.

Privacy rules:

* store only necessary content
* separate original intent from derived summaries
* avoid secret values
* restrict cross-project access
* support retention
* support archival
* support policy-controlled deletion
* control external disclosure

---

# 91. Task Retention

Retention applies to:

* Task current state
* original intent
* transition history
* outcomes
* references
* notes
* approvals
* evidence links

Terminal Task retention is generally longer than transient execution diagnostics.

Exact duration belongs to policy and Specification.

---

# 92. Task Deletion

Hard deletion of Task data is exceptional.

Possible alternatives:

* archival
* tombstone
* anonymization
* redaction
* restricted access

## 92.1 Deletion Rules

* authorization required.
* audit requirements preserved.
* external references remain understandable.
* child relationships are handled.
* derived projections are removed.
* Memory cleanup is triggered.
* Knowledge is not deleted automatically merely because a source Task is deleted.
* legal or project hold is respected.

---

# 93. Task Audit

Audit-worthy Task actions include:

* creation by external client
* project change
* classification lowering
* privileged constraint removal
* approval-related transition
* cancellation
* completion
* failure disposition
* reopening
* archival
* deletion
* cross-project relationship

Audit records are separate from ordinary Task Events where security policy requires.

---

# 94. Task Observability

Operational observability may include:

* Task count by state
* active Task duration
* awaiting-input duration
* awaiting-approval duration
* blocked duration
* cancellation duration
* failure rate
* completion rate
* reopening rate
* child Task count
* Workflow count per Task
* unknown external-state count

Metrics do not replace Task state.

---

# 95. Task Concurrency

Concurrency scenarios include:

* Human edits while Planner reads
* cancellation during Workflow execution
* completion during late Tool result
* duplicate activation
* simultaneous owner change
* concurrent child Task creation
* reopening during archival

## 95.1 Concurrency Controls

* expected version
* idempotency key
* atomic transition
* outbox Event
* relationship validation
* duplicate command detection

---

# 96. Duplicate Command Handling

Commands that may be retried should carry a Command ID or idempotency key.

Examples:

* CreateTask
* ActivateTask
* RequestTaskCancellation
* CompleteTask
* ArchiveTask

A duplicate command should return the prior compatible result rather than repeat side effects.

---

# 97. Task Transaction Boundary

A Task mutation transaction should include:

* Task state update
* Task version update
* transition record
* related Task Event outbox entry

Example:

```text id="task003"
Task State: Active -> Completed
+
Completion Outcome
+
Transition Record
+
TaskCompleted Outbox Event
```

Cross-Aggregate updates occur through subsequent coordination.

---

# 98. Task Recovery

After Host restart, Task recovery may inspect:

* current Task state
* active Workflow references
* cancellation intent
* awaiting approval
* blockers
* unknown external state
* version
* last transition

## 98.1 Recovery Decisions

* remain Active
* become Blocked
* become Suspended
* continue Cancelling
* request Human review
* evaluate failure
* evaluate completion

Recovery does not infer success from process restart.

---

# 99. Task and Host Shutdown

During graceful shutdown:

* no new Task activation begins
* active Task state remains durable
* related Workflow state is persisted
* cancellation intent is preserved
* Task may remain Active or become Suspended according to policy
* shutdown does not imply Task failure

---

# 100. Task and Local First

A Task may include a Local First constraint or policy.

Local First means:

* Local AI is preferred
* local Context remains local
* local Tools are preferred
* external disclosure is not automatic
* Frontier requires escalation policy
* network use remains explicit

Local First does not prohibit approved remote Tools or GitHub operations when the Task requires them.

---

# 101. Task and Frontier Escalation

The Task may reference an Escalation.

The Task does not contain the Disclosure Package.

Task-level rules:

* escalation must serve the Task objective.
* escalation scope must not exceed Task scope.
* provider approval is preserved.
* Task classification is considered.
* escalation failure does not automatically fail the Task.
* Local evidence is preserved.

---

# 102. Task and Protected Branches

A Task targeting a protected branch must preserve:

* repository
* branch
* intended changes
* approval requirement
* approval reference
* commit reference
* remote verification

A general Task approval does not automatically authorize a protected branch push unless scope explicitly includes it.

---

# 103. Task and Human Changes

If a repository contains uncommitted Human changes:

* Task execution must detect them.
* Agent09 must avoid overwriting them.
* Task may become Blocked or AwaitingInput.
* separate worktree may be used.
* Human approval may be required.
* state is preserved in evidence.

---

# 104. Task Validation Service

A Task Validation Service may evaluate:

* intent completeness
* project validity
* relationship cycles
* classification
* constraint consistency
* acceptance criteria
* authorization context
* external reference validity

The service returns validation results.

It does not perform I/O directly unless coordinated through Application ports.

---

# 105. Task Readiness Policy

A Task Readiness Policy returns:

* Ready
* NotReady
* AwaitingInput
* Blocked
* Rejected

It includes:

* decision
* reasons
* missing requirements
* policy version
* timestamp

---

# 106. Task Completion Policy

A Task Completion Policy evaluates:

* Task objective
* acceptance criteria
* child Task outcomes
* Workflow outcomes
* evidence
* approvals
* external verification
* Human acceptance

It returns:

* Complete
* Incomplete
* AwaitingEvidence
* AwaitingHuman
* Invalid

---

# 107. Task Failure Policy

A Task Failure Policy evaluates:

* unrecoverable failure
* retry exhaustion
* recovery exhaustion
* permanent blocker
* Human disposition
* policy rejection

It must not collapse cancellation into failure.

---

# 108. Task Cancellation Policy

A Task Cancellation Policy evaluates:

* cancellable state
* active operations
* non-cancellable side effects
* required cleanup
* authorization
* force rules
* unknown state

---

# 109. Task Relationship Policy

A Task Relationship Policy validates:

* type
* direction
* project scope
* cycle
* terminal state compatibility
* duplicate relationship
* authorization

---

# 110. Task Reopening Policy

A Task Reopening Policy evaluates:

* terminal state
* reason
* actor
* time
* project validity
* evidence
* prior Plan
* prior approval
* retention state
* security policy

---

# 111. Task Domain Service Boundaries

Task Domain Services may depend on:

* Task entities
* Task Value Objects
* policy inputs
* current time abstraction
* current versions
* relationship graph snapshot

They do not depend on:

* database SDK
* Git SDK
* AI provider
* HTTP
* filesystem
* UI
* Event Bus implementation

---

# 112. Task Repository Port

The Application Layer may depend on a Task Repository port supporting logical operations such as:

* load Task
* save Task
* check version
* search Task summaries
* load relationship graph
* append transition atomically
* store outbox Event

Exact interface and persistence implementation belong to later Specifications.

---

# 113. Task Read Model

A Task read model may include:

* Task ID
* title
* state
* priority
* project
* requester
* owner
* classification
* progress
* active Workflow
* blocker
* approval summary
* child summary
* last updated
* version

Read models may be denormalized.

---

# 114. Task Progress

Task progress is derived.

Possible inputs:

* completed acceptance criteria
* child Task outcomes
* Workflow progress
* active Executions
* pending approvals
* blockers

Progress must not be stored as authoritative completion truth.

---

# 115. Task Risk

Task risk may be derived from:

* destructive operation
* protected branch
* Frontier disclosure
* sensitive data
* external side effect
* non-idempotent Tool
* unknown external state
* high-impact dependency
* privileged process execution

Risk may influence approval and scheduling.

Risk does not replace authorization.

---

# 116. Task Scheduling Inputs

Scheduling may consider:

* priority
* readiness
* dependencies
* resource availability
* approval
* Human hold
* project policy
* deadline
* risk
* fairness

The Task Aggregate owns priority and state.

A scheduler owns queue placement.

---

# 117. Task Deadline

A Task may have an optional deadline.

Deadline rules:

* deadline is not a guarantee.
* deadline does not bypass security.
* deadline may influence scheduling.
* expired deadline does not automatically fail Task.
* deadline change is recorded.
* time zone is explicit where relevant.

---

# 118. Task Service-Level Objective

A project may define SLO-like expectations for:

* activation time
* approval response
* completion time
* blocker response
* recovery time

Such expectations are policy and observability concerns.

They do not alter Task state automatically unless specified.

---

# 119. Task Error Model

Task-specific errors may include:

* TaskNotFound
* TaskVersionConflict
* InvalidTaskState
* InvalidTaskTransition
* TaskNotReady
* TaskAlreadyTerminal
* TaskRelationshipCycle
* TaskDependencyUnsatisfied
* TaskAuthorizationDenied
* TaskApprovalRequired
* TaskCompletionEvidenceMissing
* TaskCancellationInProgress
* TaskReopeningDenied
* TaskArchived
* TaskClassificationViolation
* TaskProjectMismatch

Exact error contracts belong to API Specifications.

---

# 120. Example: Documentation Task

```text id="task004"
Create Task
  Objective: Define Task Domain model
  Project: Agent09
  File: docs/03-Domain/0310-TaskModel.md
  Acceptance:
    - Document exists
    - Git diff check passes
    - Commit exists
    - Remote main contains commit
        |
        v
Task Ready
        |
        v
Task Active
        |
        v
Workflow Executes
        |
        v
Commit Verified
        |
        v
Remote Push Verified
        |
        v
Task Completed
```

---

# 121. Example: Task Awaiting Input

```text id="task005"
Task Active
    |
    v
Target Repository Missing
    |
    v
Task AwaitingInput
    |
    v
Human Provides Repository
    |
    v
Task Active
```

The missing repository is not guessed.

---

# 122. Example: Task Awaiting Approval

```text id="task006"
Task Active
    |
    v
Plan Requires Push to main
    |
    v
Approval Request Created
    |
    v
Task AwaitingApproval
    |
    +--> Approved -> Active
    |
    +--> Rejected -> Blocked or Cancelled by policy
```

Approval rejection is not automatically a system failure.

---

# 123. Example: Task Cancellation

```text id="task007"
Task Active
    |
    v
Human Requests Cancellation
    |
    v
Task Cancelling
    |
    +--> Model Invocation Cancelled
    +--> Workflow Stops New Steps
    +--> Tool Invocation Cancellation Requested
    |
    v
Cleanup and State Verification
    |
    v
Task Cancelled
```

---

# 124. Example: Task Failure

```text id="task008"
Task Active
    |
    v
Workflow Fails
    |
    v
Recovery Exhausted
    |
    v
Completion Impossible
    |
    v
Task Failed
```

The failure includes evidence and recovery history.

---

# 125. Example: Task Reopening

```text id="task009"
Task Completed
    |
    v
Remote Verification Reveals Missing Commit
    |
    v
Human Requests Reopening
    |
    v
Reopening Policy Approves
    |
    v
Task Ready
    |
    v
New Plan and Workflow
```

The prior completion outcome remains historical.

---

# 126. Example: Parent and Child Tasks

```text id="task010"
Parent Task: Complete Agent09 Domain Documentation
    |
    +--> Child: 0300 Domain Overview
    +--> Child: 0310 Task Model
    +--> Child: 0320 Workflow Model
    +--> Child: 0330 Execution Model
    +--> Child: 0340 Tool Model
    +--> Child: 0350 Agent Model
    +--> Child: 0360 Knowledge Model
    +--> Child: 0370 Event Model
```

The parent completion policy may require all children to complete.

---

# 127. Example: Unknown External State

```text id="task011"
Task Active
    |
    v
Git Push Connection Lost
    |
    v
Execution Unknown
    |
    v
Task Suspended
    |
    v
Remote Branch Inspected
    |
    +--> Commit Found -> Active or Complete
    |
    +--> Commit Missing -> Retry Evaluation
```

The Task is not completed until required verification succeeds.

---

# 128. Domain Test Scenarios

Required Task tests should cover:

* create Draft Task
* create Ready Task
* reject missing intent
* activate Ready Task
* reject Draft activation
* add constraint
* reject contradictory constraint
* add acceptance criterion
* change priority
* reject stale version
* create child Task
* reject parent cycle
* block Task
* unblock Task
* suspend Task
* resume Task
* request cancellation
* complete cancellation
* fail Task
* complete Task
* reject completion without evidence
* archive terminal Task
* reject active archival
* reopen completed Task
* preserve prior outcome
* invalidate stale approval
* handle duplicate command

---

# 129. Architecture Tests

Architecture tests should verify:

* Task Domain does not reference Infrastructure SDKs.
* Task Aggregate does not invoke Tools.
* Task Aggregate does not invoke AI.
* Task Aggregate does not access storage directly.
* Task state changes occur through Aggregate methods or approved Domain behavior.
* Task does not own Workflow state.
* original intent cannot be overwritten.
* secret types do not appear in Task contracts.

---

# 130. Persistence Tests

Persistence tests should verify:

* Task round trip
* version preservation
* transition history
* relationship persistence
* acceptance criteria
* constraints
* outcome
* archival
* reopening
* concurrency conflict
* transaction with outbox Event

---

# 131. Security Tests

Security tests should verify:

* unauthorized Task access denied
* cross-project access denied
* classification lowering denied without authority
* secret-like fields rejected or redacted
* protected branch approval required
* completion cannot bypass evidence
* reopening requires authorization
* audit generated for privileged Task actions

---

# 132. Migration Considerations

Task schema evolution must preserve:

* Task ID
* original intent
* current state
* transition history
* version
* requester
* project
* classification
* relationships
* outcomes

A migration must not reinterpret historical state silently.

Breaking state-model changes require migration guidance and possibly an ADR.

---

# 133. Compatibility Considerations

Compatibility applies to:

* Task state names
* Task Event schemas
* Task command contracts
* Task read models
* relationship types
* acceptance-criterion states
* failure categories
* outcome formats

Removed states or changed meanings are breaking changes.

---

# 134. Initial Implementation Baseline

The initial implementation should provide:

* Task ID
* original intent
* title
* objective
* description
* project
* requester
* owner
* priority
* classification
* state
* constraints
* acceptance criteria
* parent and child references
* dependency references
* transition history
* version
* cancellation
* completion
* failure
* reopening
* archival
* Task Events
* optimistic concurrency
* Task Repository port
* Task Domain tests

---

# 135. Future Evolution

Future Task capabilities may include:

* richer Task dependency graph
* recurring Tasks
* Task templates
* scheduled activation
* multi-project Tasks
* team assignment
* organization policy
* Task cost budget
* Task resource budget
* Task SLA
* automatic duplicate detection
* advanced risk scoring
* Task portfolio views
* Task import and export

These additions must preserve Task identity, Human authority, and state ownership.

---

# 136. Out of Scope

This document does not select:

* database
* ORM
* Event Store
* Task ID format
* state-machine library
* validation framework
* authorization framework
* scheduling algorithm
* UI layout
* command bus
* mediator
* serialization library
* API route
* exact retention period
* exact archive storage
* exact search technology

Those decisions belong to Specifications, API, Development, or ADR documents.

---

# 137. Traceability

## 137.1 Derived From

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

## 137.2 Referenced By

* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/`
* `docs/05-API/`
* `docs/06-Development/`
* `docs/07-ADR/`
* Task implementation
* Task Application Services
* Task API
* Task persistence
* Task tests
* Workflow coordination
* authorization policy

---

# 138. References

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
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
