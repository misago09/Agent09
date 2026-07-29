# 0300-DomainOverview.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Domain Overview                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| Document ID  | DOM-0300                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Version      | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| Owner        | Agent09 Domain Team                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md`, `docs/02-architecture/0270-DeploymentArchitecture.md`, `docs/02-architecture/0280-ExtensionArchitecture.md`, `docs/02-architecture/0290-SecurityArchitecture.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |

---

# 1. Purpose

This document defines the Domain overview of Agent09.

It establishes:

* The Core Domain
* supporting subdomains
* generic subdomains
* bounded contexts
* Domain responsibilities
* Aggregate boundaries
* entities
* Value Objects
* Domain Services
* Domain Events
* Commands and Queries
* state ownership
* invariants
* lifecycle relationships
* Context relationships
* ubiquitous language
* extension boundaries
* security boundaries
* traceability to Architecture documents

This document provides the conceptual foundation for the detailed Domain documents:

* `0310-TaskModel.md`
* `0320-WorkflowModel.md`
* `0330-ExecutionModel.md`
* `0340-ToolModel.md`
* `0350-AgentModel.md`
* `0360-KnowledgeModel.md`
* `0370-EventModel.md`

---

# 2. Scope

This document covers the Domain concepts required to represent and coordinate:

* Human intent
* Tasks
* Task decomposition
* Context assembly
* reasoning
* Local AI use
* Frontier escalation
* Execution Plans
* approval
* Workflows
* Workflow Steps
* Executions
* Execution Attempts
* Tool capabilities
* Tool Invocations
* Memory
* Knowledge
* Events
* artifacts
* policies
* state transitions
* failure and recovery
* external-system uncertainty

This document does not define:

* Exact C# classes
* exact namespaces
* exact method signatures
* exact persistence schema
* exact API payloads
* exact serialization formats
* exact database tables
* exact Event Bus implementation
* exact Tool protocol
* exact AI provider protocol
* exact UI flow
* exact command-line syntax

Those details belong to Specification, API, Development, and implementation documents.

---

# 3. Domain Vision

Agent09 is an engineering automation and reasoning system that converts Human intent into controlled, observable, reviewable, and recoverable engineering work.

The Domain must represent the full path from intent to verified result.

```text id="dom001"
Human Intent
    |
    v
Task
    |
    v
Context
    |
    v
Reasoning
    |
    v
Execution Plan
    |
    v
Approval
    |
    v
Workflow
    |
    v
Execution
    |
    v
Tool Invocation
    |
    v
Verified Result
    |
    +--> Memory
    |
    +--> Knowledge Candidate
```

The Domain must preserve:

* original Human intent
* decision history
* state history
* source provenance
* approval scope
* execution evidence
* external-system references
* failure history
* recovery decisions
* Knowledge authority

---

# 4. Core Domain

The Core Domain of Agent09 is:

> Controlled reasoning and execution of engineering Tasks through governed Workflows.

The competitive and architectural value of Agent09 is not any individual Tool or AI provider.

The Core Domain is the coordination of:

* Human intent
* project Context
* Local First reasoning
* optional Frontier escalation
* Plan creation
* approval
* Workflow execution
* Tool isolation
* verification
* recovery
* Knowledge capture

---

# 5. Core Domain Problem

Engineering automation systems often fail because they:

* lose original intent
* hide reasoning
* execute without approval
* couple directly to Tools
* treat model output as authority
* cannot recover after interruption
* cannot distinguish failure from cancellation
* cannot verify external side effects
* leak project data externally
* store generated output without provenance
* treat temporary Memory as durable Knowledge
* create untraceable changes

Agent09 addresses these problems through explicit Domain ownership and lifecycle models.

---

# 6. Domain Goals

The Domain model must:

1. Preserve Human intent.
2. Maintain clear state ownership.
3. Separate planning from execution.
4. Separate capabilities from Tool implementations.
5. Keep AI output untrusted.
6. Preserve Local First behavior.
7. Make Frontier disclosure explicit.
8. Represent Human approval.
9. Represent retry and recovery.
10. Represent external uncertainty.
11. Preserve state history.
12. Preserve provenance.
13. Separate Memory from Knowledge.
14. Support replaceable Infrastructure.
15. Remain independent of UI, storage, and provider SDKs.
16. Support deterministic policy enforcement.
17. Remain testable without external systems.
18. Support safe extension.
19. Preserve auditability.
20. Keep Human authority final.

---

# 7. Ubiquitous Language

## 7.1 Human

The person who provides intent, grants approval, reviews results, or exercises final authority.

## 7.2 Task

A durable representation of Human intent and desired engineering outcome.

## 7.3 Context

The selected, classified, and provenance-preserving information required for reasoning or execution.

## 7.4 Context Request

A request describing what Context is needed for a specific purpose.

## 7.5 Context Item

A selected source item with provenance, version, classification, and relevance.

## 7.6 Context Package

An immutable set of Context Items prepared for a specific reasoning operation.

## 7.7 Reasoning Operation

A governed request for AI-assisted reasoning.

## 7.8 Model Invocation

One attempt to invoke one model through one provider.

## 7.9 Escalation

The transition from Local reasoning attempts to an approved Frontier reasoning path.

## 7.10 Execution Plan

A versioned proposal describing how a Task should be completed.

## 7.11 Plan Step

A capability-oriented unit within an Execution Plan.

## 7.12 Approval

A Human or authorized policy decision permitting a defined action or scope.

## 7.13 Workflow

A durable orchestration of approved Plan Steps.

## 7.14 Workflow Step

A runtime representation of a Plan Step within a Workflow.

## 7.15 Execution

A managed attempt to accomplish one Workflow Step.

## 7.16 Execution Attempt

One concrete attempt within an Execution.

## 7.17 Capability

A provider-neutral description of what a Tool or provider can perform.

## 7.18 Tool

An extension that implements one or more capabilities.

## 7.19 Tool Invocation

One request to one Tool implementation.

## 7.20 Artifact

A file or large output produced or consumed during reasoning or execution.

## 7.21 Memory

Bounded working context retained for ongoing or recent activity.

## 7.22 Knowledge

Durable, governed, provenance-preserving engineering information.

## 7.23 Knowledge Candidate

A potential Knowledge item awaiting validation and approval.

## 7.24 Domain Event

An immutable statement that something meaningful occurred in the Domain.

## 7.25 Policy

A deterministic rule governing authorization, transition, escalation, retry, approval, disclosure, or retention.

## 7.26 External State

State owned by an external system such as GitHub, Git, Visual Studio, PowerPoint, an AI provider, or an MCP server.

## 7.27 Unknown External State

A condition where Agent09 cannot determine whether an external side effect completed.

---

# 8. Domain Classification

Agent09 separates the Domain into:

* Core subdomains
* supporting subdomains
* generic subdomains

---

# 9. Core Subdomains

## 9.1 Task Management

Represents Human intent, desired outcome, constraints, relationships, and Task lifecycle.

## 9.2 Reasoning Coordination

Coordinates Context, Local AI, Frontier escalation, validation, and reasoning results.

## 9.3 Planning

Creates capability-oriented Execution Plans with risk, dependencies, approval, and recovery information.

## 9.4 Workflow Orchestration

Transforms approved Plans into durable, recoverable Workflows.

## 9.5 Execution Coordination

Coordinates Execution Attempts and Tool Invocations while preserving ownership, retry, cancellation, and external-state rules.

These subdomains together form the Core Domain.

---

# 10. Supporting Subdomains

## 10.1 Context Management

Collects, classifies, ranks, and packages sources for reasoning.

## 10.2 Tool Management

Registers Tools, resolves capabilities, tracks health, and coordinates Tool Invocations.

## 10.3 Memory Management

Retains bounded working context.

## 10.4 Knowledge Management

Validates, versions, approves, stores, and retrieves durable Knowledge.

## 10.5 Approval Management

Represents and validates approval scope and lifecycle.

## 10.6 Artifact Management

Registers, classifies, verifies, and retains large outputs.

## 10.7 Event Management

Defines Domain Events, correlation, causation, and publication boundaries.

---

# 11. Generic Subdomains

Generic subdomains may include:

* authentication
* authorization
* Configuration
* logging
* tracing
* metrics
* secret retrieval
* storage
* serialization
* process management
* network transport
* scheduling
* time
* identifier generation

These capabilities support the Domain but are not the primary differentiating value of Agent09.

---

# 12. Bounded Context Overview

Agent09 may organize Domain concepts into the following logical bounded contexts.

| Bounded Context   | Primary Responsibility                  |
| ----------------- | --------------------------------------- |
| Task Context      | Human intent and Task lifecycle         |
| Context Context   | Context Requests and Context Packages   |
| Reasoning Context | reasoning, Model Invocation, Escalation |
| Planning Context  | Execution Plans and Plan Steps          |
| Approval Context  | approval requests and decisions         |
| Workflow Context  | Workflow and Workflow Step lifecycle    |
| Execution Context | Executions and Execution Attempts       |
| Tool Context      | capabilities, Tools, Tool Invocations   |
| Memory Context    | bounded working Memory                  |
| Knowledge Context | governed durable Knowledge              |
| Artifact Context  | large outputs and references            |
| Event Context     | Domain Event meaning and compatibility  |

Logical bounded contexts do not necessarily require separate processes or assemblies.

---

# 13. Context Map

```text id="dom002"
+----------------+
| Task Context   |
+-------+--------+
        |
        v
+----------------+
| Context Context|
+-------+--------+
        |
        v
+----------------+
| Reasoning      |
| Context        |
+-------+--------+
        |
        v
+----------------+
| Planning       |
| Context        |
+-------+--------+
        |
        v
+----------------+
| Approval       |
| Context        |
+-------+--------+
        |
        v
+----------------+
| Workflow       |
| Context        |
+-------+--------+
        |
        v
+----------------+
| Execution      |
| Context        |
+-------+--------+
        |
        v
+----------------+
| Tool Context   |
+----------------+

Memory, Knowledge, Artifact, and Event Contexts support
multiple contexts through explicit contracts.
```

---

# 14. Context Relationship Rules

1. Task Context provides Task identity and intent.
2. Context Context consumes Task references but does not own Task state.
3. Reasoning Context consumes Context Packages.
4. Planning Context consumes Task and validated Reasoning results.
5. Approval Context evaluates defined approval requests.
6. Workflow Context consumes approved Execution Plans.
7. Execution Context consumes executable Workflow Steps.
8. Tool Context performs capabilities for Executions.
9. Memory Context stores bounded context from multiple operations.
10. Knowledge Context stores governed durable information.
11. Artifact Context stores large content and evidence.
12. Event Context defines asynchronous facts without transferring ownership.

---

# 15. Aggregate Overview

The principal Aggregates are:

| Aggregate                        | Root                         |
| -------------------------------- | ---------------------------- |
| Task Aggregate                   | Task                         |
| Context Package Aggregate        | Context Package              |
| Reasoning Aggregate              | Reasoning Operation          |
| Escalation Aggregate             | Escalation                   |
| Execution Plan Aggregate         | Execution Plan               |
| Approval Aggregate               | Approval Request             |
| Workflow Aggregate               | Workflow                     |
| Execution Aggregate              | Execution                    |
| Tool Registration Aggregate      | Tool Registration            |
| Tool Invocation Aggregate        | Tool Invocation              |
| Memory Aggregate                 | Memory Entry or Memory Scope |
| Knowledge Aggregate              | Knowledge Entry              |
| Artifact Aggregate               | Artifact                     |
| Extension Registration Aggregate | Extension Registration       |

---

# 16. Aggregate Design Principles

## 16.1 One Aggregate Owns Each Invariant

An invariant requiring immediate consistency belongs within one Aggregate where practical.

## 16.2 Cross-Aggregate References Use Identity

Aggregates reference one another by stable identity rather than embedding mutable Aggregate graphs.

## 16.3 Cross-Aggregate Coordination Uses Application Services

Application components coordinate:

* Task to Context
* Context to Reasoning
* Plan to Workflow
* Workflow to Execution
* Execution to Tool Invocation
* Memory to Knowledge Candidate

## 16.4 Aggregate Changes Are Atomic

One command changes one Aggregate atomically where practical.

## 16.5 History Is Preserved

Terminal records and transition history are immutable.

## 16.6 External Systems Are Not Aggregates

GitHub, Visual Studio, PowerPoint, AI providers, and MCP servers remain external systems.

Agent09 stores references and verified results.

---

# 17. Task Aggregate

The Task Aggregate represents durable Human intent.

## 17.1 Root

`Task`

## 17.2 Child Entities

Potential child entities include:

* Task Constraint
* Acceptance Criterion
* Task Relationship
* Task Comment
* Task State Transition

## 17.3 Value Objects

* Task ID
* Task Title
* Task Objective
* Priority
* Task State
* Project Reference
* Human Reference
* Classification
* Timestamp
* Version

## 17.4 Responsibilities

* preserve original intent
* manage Task state
* manage priority
* manage parent and child relationships
* preserve constraints
* preserve acceptance criteria
* handle cancellation intent
* link Plans and Workflows
* determine terminal Task outcome

## 17.5 Primary Invariants

* Task ID is stable.
* original Human intent is preserved.
* completed Task cannot return to active without explicit reopening policy.
* cancelled Task cannot become completed silently.
* Task relationships cannot form cycles.
* Task terminal state requires valid evidence or explicit Human decision.
* stale Task mutation is rejected.

Detailed rules belong to `0310-TaskModel.md`.

---

# 18. Context Package Aggregate

The Context Package Aggregate represents immutable Context prepared for one purpose.

## 18.1 Root

`ContextPackage`

## 18.2 Child Entities

* Context Item
* Omission Record
* Transformation Record
* Disclosure Eligibility Record

## 18.3 Value Objects

* Context Package ID
* Context Request ID
* source reference
* source version
* relevance score
* token estimate
* classification
* provenance
* content hash

## 18.4 Responsibilities

* preserve selected sources
* preserve provenance
* preserve classification
* record omissions
* record compression
* record redaction
* enforce token budget
* produce immutable reasoning input

## 18.5 Primary Invariants

* Context Package is immutable after creation.
* required sources are present.
* secret content is excluded.
* source provenance is present.
* token estimate is valid.
* omitted required source causes failure.
* derived content retains source reference.

---

# 19. Reasoning Aggregate

The Reasoning Aggregate represents a governed reasoning operation.

## 19.1 Root

`ReasoningOperation`

## 19.2 Child Entities

* Model Invocation
* Reasoning Attempt
* Validation Result
* Reasoning Result Reference

## 19.3 Value Objects

* Reasoning Operation ID
* reasoning type
* provider category
* model reference
* retry policy
* timeout policy
* token usage
* latency
* failure classification

## 19.4 Responsibilities

* initiate Local reasoning
* track attempts
* track Model Invocations
* validate provider output
* determine reasoning success
* determine escalation eligibility
* preserve reasoning history
* produce validated result

## 19.5 Primary Invariants

* Model output is not accepted without validation.
* attempt numbers are monotonic.
* terminal Model Invocation is immutable.
* reasoning success requires a validated result.
* Local failure history is preserved before escalation.
* cancelled reasoning is not reported as failed.
* provider completion does not imply reasoning success.

Detailed rules are included in `0350-AgentModel.md`.

---

# 20. Escalation Aggregate

The Escalation Aggregate governs optional Frontier reasoning.

## 20.1 Root

`Escalation`

## 20.2 Child Entities

* Local Failure Summary
* Disclosure Package
* Escalation Attempt
* Frontier Result Reference

## 20.3 Value Objects

* Escalation ID
* trigger
* provider reference
* disclosure scope
* approval reference
* escalation state
* expiration
* classification

## 20.4 Responsibilities

* preserve Local failure evidence
* evaluate escalation policy
* request approval
* bind provider and purpose
* bind Disclosure Package
* track Frontier invocation
* preserve external disclosure history
* determine final escalation outcome

## 20.5 Primary Invariants

* Frontier use requires valid escalation.
* Disclosure Package is provider-specific.
* secret content is excluded.
* approval scope matches disclosure scope.
* expired approval is invalid.
* broader disclosure requires new approval.
* Frontier result is untrusted.
* Local history is retained.

---

# 21. Execution Plan Aggregate

The Execution Plan Aggregate represents a versioned proposal for Task completion.

## 21.1 Root

`ExecutionPlan`

## 21.2 Child Entities

* Plan Step
* Plan Dependency
* Plan Risk
* Plan Assumption
* Plan Acceptance Criterion
* Plan Approval Requirement

## 21.3 Value Objects

* Plan ID
* Plan Version
* Plan State
* Capability Reference
* Step Sequence
* Dependency
* Risk Level
* Recovery Guidance
* Approval Requirement

## 21.4 Responsibilities

* decompose Task intent
* describe capability-oriented work
* establish dependencies
* identify risks
* identify approvals
* define acceptance criteria
* define retry eligibility
* define recovery guidance
* support versioning
* support supersession

## 21.5 Primary Invariants

* Plan dependencies are acyclic.
* Plan references capabilities rather than Tool implementations.
* approved Plan is immutable.
* material change creates a new version.
* Plan approval applies to one version.
* required acceptance criteria are present.
* required capability must be declared.
* plan cannot bypass Human policy.

---

# 22. Approval Aggregate

The Approval Aggregate represents a decision on a defined action.

## 22.1 Root

`ApprovalRequest`

## 22.2 Child Entities

* Approval Decision
* Approval Revocation
* Scope Element

## 22.3 Value Objects

* Approval ID
* approval state
* actor identity
* target
* scope
* expiration
* risk
* rationale
* timestamp

## 22.4 Responsibilities

* preserve requested scope
* preserve risk summary
* preserve affected targets
* record approver
* record decision
* record expiration
* record revocation
* determine current validity

## 22.5 Primary Invariants

* one approval request has at most one initial decision.
* decision is immutable.
* revocation is separate from rejection.
* expired approval is invalid.
* scope cannot expand after approval.
* approval cannot transfer to another Task or Plan.
* approval cannot authorize an unlisted provider or branch.

---

# 23. Workflow Aggregate

The Workflow Aggregate represents durable orchestration of an approved Plan.

## 23.1 Root

`Workflow`

## 23.2 Child Entities

* Workflow Step
* Workflow Dependency
* Workflow Transition
* Recovery Decision
* Workflow Result

## 23.3 Value Objects

* Workflow ID
* Workflow State
* Step State
* Plan Reference
* Progress
* Retry Count
* Cancellation Intent
* Recovery State
* Version

## 23.4 Responsibilities

* instantiate Plan Steps
* coordinate dependencies
* schedule ready Steps
* wait for approval
* track active Executions
* track completion
* track failure
* coordinate recovery
* coordinate cancellation
* produce Workflow result

## 23.5 Primary Invariants

* Workflow references one Plan version.
* Workflow Steps correspond to Plan Steps.
* dependency rules are preserved.
* only ready Steps may execute.
* terminal Workflow cannot schedule new work.
* cancellation intent propagates safely.
* Step success requires accepted Execution result.
* Workflow success requires all required Steps to succeed.
* optional Step failure is handled according to Plan policy.
* Workflow history is immutable.

Detailed rules belong to `0320-WorkflowModel.md`.

---

# 24. Execution Aggregate

The Execution Aggregate represents managed performance of one Workflow Step.

## 24.1 Root

`Execution`

## 24.2 Child Entities

* Execution Attempt
* Attempt Failure
* Attempt Result
* Tool Invocation Reference
* External State Verification

## 24.3 Value Objects

* Execution ID
* Execution State
* Attempt Number
* Capability Reference
* Timeout
* Retry Policy
* Cancellation State
* Failure Classification
* Result Reference

## 24.4 Responsibilities

* initiate an Execution Attempt
* enforce attempt sequencing
* track Tool Invocation references
* handle timeout
* handle cancellation
* classify failure
* evaluate retry
* preserve uncertain external state
* produce accepted result

## 24.5 Primary Invariants

* one Execution belongs to one Workflow Step.
* attempt number is monotonic.
* terminal Attempt is immutable.
* retry creates a new Attempt.
* cancellation is distinct from failure.
* timeout is distinct from cancellation.
* non-idempotent unknown state prevents blind retry.
* Execution success requires validated result.
* required artifacts must exist for success.

Detailed rules belong to `0330-ExecutionModel.md`.

---

# 25. Tool Registration Aggregate

The Tool Registration Aggregate represents one registered Tool implementation.

## 25.1 Root

`ToolRegistration`

## 25.2 Child Entities

* Capability Registration
* Tool Health Record
* Tool Dependency Record

## 25.3 Value Objects

* Tool ID
* Tool Version
* capability
* lifecycle state
* trust level
* platform
* Worker Reference
* permission declaration
* health state

## 25.4 Responsibilities

* register Tool identity
* register capabilities
* track lifecycle
* track trust
* track health
* expose compatibility
* enable capability resolution
* disable unavailable Tool

## 25.5 Primary Invariants

* Tool identity is stable.
* capability version is explicit.
* blocked Tool cannot be available.
* untrusted Tool cannot run in-process.
* unavailable Tool cannot receive normal invocation.
* Tool registration does not grant permission.
* duplicate identity conflict is explicit.

Detailed rules belong to `0340-ToolModel.md`.

---

# 26. Tool Invocation Aggregate

The Tool Invocation Aggregate represents one Tool operation.

## 26.1 Root

`ToolInvocation`

## 26.2 Child Entities

* Progress Record
* Tool Result
* Tool Failure
* External Operation Reference
* Output Artifact Reference

## 26.3 Value Objects

* Tool Invocation ID
* Tool ID
* capability
* invocation state
* timeout
* cancellation support
* idempotency classification
* input reference
* result reference
* failure classification

## 26.4 Responsibilities

* bind Tool to Execution
* preserve input reference
* track lifecycle
* preserve progress
* preserve output
* preserve artifacts
* classify external state
* support cancellation
* expose normalized result

## 26.5 Primary Invariants

* Tool Invocation belongs to one Execution Attempt.
* Tool capability matches requested capability.
* terminal result is immutable.
* secret values are excluded.
* provider-specific output is normalized.
* unknown external state is explicit.
* Tool Invocation cannot mutate Workflow state.
* Tool cannot invoke another Tool directly.

---

# 27. Memory Aggregate

The Memory Aggregate represents bounded working context.

## 27.1 Root

Implementation may use:

* `MemoryEntry`
* `MemoryScope`

The exact Aggregate choice belongs to detailed design.

## 27.2 Value Objects

* Memory Entry ID
* Memory Scope
* source reference
* classification
* expiry
* retention policy
* project reference
* Human reference
* Task reference
* Workflow reference

## 27.3 Responsibilities

* retain working context
* enforce scope
* enforce expiry
* support retrieval
* support summarization
* support deletion
* preserve source reference
* support Knowledge candidate creation

## 27.4 Primary Invariants

* Memory is non-authoritative.
* Memory is scope-isolated.
* secret values are prohibited.
* expired Memory is excluded from normal retrieval.
* deleted Memory is excluded.
* Memory does not become Knowledge automatically.
* cross-project retrieval is prohibited unless explicitly authorized.

---

# 28. Knowledge Aggregate

The Knowledge Aggregate represents durable governed engineering information.

## 28.1 Root

`KnowledgeEntry`

## 28.2 Child Entities

* Knowledge Version
* Provenance Record
* Authority Record
* Supersession Record
* Knowledge Relation

## 28.3 Value Objects

* Knowledge Entry ID
* Knowledge Type
* Knowledge State
* Knowledge Version
* source reference
* authority
* classification
* content hash
* approval reference

## 28.4 Responsibilities

* preserve durable content
* preserve provenance
* preserve authority
* manage version
* manage supersession
* manage classification
* support approval
* support search and retrieval
* preserve source relationships

## 28.5 Primary Invariants

* provenance is mandatory.
* authority is explicit.
* raw AI output is not authoritative Knowledge.
* approved Knowledge version is immutable.
* superseded Knowledge remains traceable.
* source document remains authoritative where applicable.
* secret content is prohibited.
* derived index is not authoritative.

Detailed rules belong to `0360-KnowledgeModel.md`.

---

# 29. Artifact Aggregate

The Artifact Aggregate represents a large file or output.

## 29.1 Root

`Artifact`

## 29.2 Child Entities

* Artifact Version
* Artifact Relation
* Integrity Record
* Retention Record

## 29.3 Value Objects

* Artifact ID
* artifact type
* path or URI
* content hash
* media type
* classification
* size
* retention
* producer reference

## 29.4 Responsibilities

* register artifact identity
* preserve producer
* preserve integrity
* preserve classification
* preserve location
* manage retention
* link related artifacts
* support deletion
* support verification

## 29.5 Primary Invariants

* content hash is present where practical.
* producer reference is preserved.
* classification is present.
* large content is not embedded in operational records.
* missing required artifact prevents successful Execution.
* artifact deletion follows policy.
* executable artifact is not trusted automatically.

---

# 30. Extension Registration Aggregate

The Extension Registration Aggregate represents a registered extension instance.

## 30.1 Root

`ExtensionRegistration`

## 30.2 Child Entities

* Extension Capability
* Permission Declaration
* Compatibility Record
* Extension Health Record
* Trust Decision

## 30.3 Value Objects

* Extension ID
* Instance ID
* extension version
* contract version
* trust level
* lifecycle state
* package hash
* deployment location

## 30.4 Responsibilities

* preserve extension identity
* preserve version
* preserve trust
* preserve permissions
* preserve compatibility
* preserve lifecycle
* preserve health
* support activation and removal

## 30.5 Primary Invariants

* discovery does not imply activation.
* activation requires valid trust.
* blocked extension cannot initialize.
* permission declaration does not grant permission.
* permission increase requires review.
* extension history remains readable after removal.

---

# 31. Entity Overview

Principal Domain entities include:

* Task
* Context Item
* Model Invocation
* Plan Step
* Approval Decision
* Workflow Step
* Execution Attempt
* Tool Capability
* Tool Result
* Memory Entry
* Knowledge Version
* Artifact Version
* Extension Capability

Entities have:

* stable identity
* lifecycle
* state
* history
* ownership within an Aggregate

---

# 32. Value Object Overview

Potential Value Objects include:

* Task ID
* Workflow ID
* Execution ID
* Tool ID
* Capability ID
* Plan Version
* State
* Priority
* Risk
* Classification
* Provenance
* Source Reference
* Project Reference
* Repository Reference
* Branch Reference
* Commit Reference
* Content Hash
* Timeout
* Retry Policy
* Approval Scope
* Disclosure Scope
* Correlation ID
* Causation ID
* Timestamp
* Version
* Error Classification

Value Objects should be:

* immutable
* validated at creation
* compared by value
* provider-neutral
* serializable through external contracts without leaking Infrastructure types

---

# 33. Domain Services

Domain Services represent rules that do not naturally belong to one entity or Value Object.

Potential Domain Services include:

* Task Relationship Validator
* Context Selection Policy
* Reasoning Validation Policy
* Escalation Eligibility Policy
* Plan Validation Service
* Approval Validity Service
* Workflow Readiness Policy
* Workflow Completion Policy
* Retry Eligibility Policy
* Recovery Classification Service
* Capability Matching Policy
* Tool Selection Policy
* Knowledge Promotion Policy
* Knowledge Supersession Policy
* Data Classification Policy
* Disclosure Policy

---

# 34. Domain Service Rules

A Domain Service:

* contains Domain logic
* remains Infrastructure-independent
* does not perform network I/O
* does not access a database directly
* does not invoke Tools
* does not call AI providers
* does not read Configuration files directly
* consumes explicit inputs
* returns deterministic Domain decisions where practical

---

# 35. Application Services

Application Services coordinate multiple Aggregates and ports.

Examples:

* Create Task
* Build Context
* Start Reasoning
* Escalate Reasoning
* Generate Plan
* Request Approval
* Start Workflow
* Dispatch Workflow Step
* Start Execution
* Invoke Tool
* Capture Memory
* Promote Knowledge
* Cancel Task
* Recover Workflow

Application Services do not replace Domain invariants.

---

# 36. Command Model

A Command expresses intent to change state.

Examples:

* CreateTask
* UpdateTaskPriority
* CancelTask
* BuildContextPackage
* StartReasoning
* RecordModelInvocationResult
* RequestEscalation
* ApproveEscalation
* CreateExecutionPlan
* ApprovePlan
* StartWorkflow
* StartWorkflowStep
* StartExecution
* RecordToolInvocationResult
* RetryExecution
* SuspendWorkflow
* ResumeWorkflow
* CaptureMemory
* CreateKnowledgeCandidate
* ApproveKnowledge
* RegisterTool
* DisableTool

---

# 37. Command Rules

* Command targets one owning boundary.
* command identity may support idempotency.
* command includes authenticated actor or system identity.
* command includes correlation.
* command is authorized before privileged mutation.
* command validates Aggregate version.
* command cannot bypass state transitions.
* command failure does not imply partial success unless explicitly represented.
* command result identifies changed state or rejection.

---

# 38. Query Model

Queries retrieve state without changing Domain state.

Examples:

* GetTask
* SearchTasks
* GetWorkflow
* GetWorkflowProgress
* GetExecutionHistory
* GetToolHealth
* SearchKnowledge
* GetContextPackageProvenance
* GetApprovalStatus
* GetArtifactMetadata
* GetActiveEscalations
* GetRecoverableWorkflows

Read models may be derived and eventually consistent.

---

# 39. Query Rules

* Query does not mutate authoritative state.
* access control applies.
* classification applies.
* stale derived data is identified where relevant.
* missing data is explicit.
* superseded Knowledge is identified.
* secret values are not returned.
* large content may be returned by reference.

---

# 40. Domain Event Overview

Domain Events represent meaningful completed facts.

Examples:

* TaskCreated
* TaskActivated
* TaskCancelled
* TaskCompleted
* ContextPackageBuilt
* ReasoningStarted
* ModelInvocationFailed
* ReasoningSucceeded
* EscalationRequested
* EscalationApproved
* ExecutionPlanCreated
* ExecutionPlanApproved
* WorkflowStarted
* WorkflowStepReady
* ExecutionStarted
* ToolInvocationStarted
* ToolInvocationCompleted
* ExecutionFailed
* WorkflowSuspended
* WorkflowCompleted
* MemoryCaptured
* KnowledgeCandidateCreated
* KnowledgeApproved
* ToolRegistered
* ToolBecameUnavailable

---

# 41. Domain Event Rules

* Event states a completed fact.
* Event is immutable.
* Event type is versioned.
* Event includes entity identity.
* Event includes correlation and causation.
* Event contains minimal necessary data.
* secret values are prohibited.
* Event publication does not transfer ownership.
* subscribers handle duplicates.
* Event failure does not undo committed source state automatically.

Detailed rules belong to `0370-EventModel.md`.

---

# 42. Correlation and Causation

## 42.1 Correlation

Correlation groups related operations within one Task or Workflow.

## 42.2 Causation

Causation identifies which Command or Event caused another action.

## 42.3 Typical Chain

```text id="dom003"
CreateTask Command
    |
    v
TaskCreated Event
    |
    v
BuildContext Command
    |
    v
ContextPackageBuilt Event
    |
    v
StartReasoning Command
```

## 42.4 Rules

* Correlation ID remains stable across the activity chain.
* Causation ID changes at each causal step.
* external provider request IDs are additional references.
* correlation does not grant authorization.

---

# 43. State Ownership

| State                   | Owner                               |
| ----------------------- | ----------------------------------- |
| Task state              | Task Aggregate                      |
| Context Package state   | Context Package Aggregate           |
| Reasoning state         | Reasoning Aggregate                 |
| Escalation state        | Escalation Aggregate                |
| Plan state              | Execution Plan Aggregate            |
| Approval state          | Approval Aggregate                  |
| Workflow state          | Workflow Aggregate                  |
| Execution state         | Execution Aggregate                 |
| Tool registration state | Tool Registration Aggregate         |
| Tool Invocation state   | Tool Invocation Aggregate           |
| Memory state            | Memory Manager and Memory Aggregate |
| Knowledge state         | Knowledge Aggregate                 |
| Artifact state          | Artifact Aggregate                  |
| Extension state         | Extension Registration Aggregate    |

No other Aggregate may directly modify owned state.

---

# 44. State Transition Principles

1. State transitions are explicit.
2. invalid transitions are rejected.
3. transition history is immutable.
4. transition includes actor or cause.
5. transition includes timestamp.
6. transition includes version.
7. terminal states are stable.
8. reopening requires explicit policy.
9. cancellation is distinct from failure.
10. timeout is distinct from cancellation.
11. rejection is distinct from failure.
12. unknown external state is distinct from failure and success.

---

# 45. Cross-Aggregate Workflow

A typical Domain coordination flow is:

```text id="dom004"
Task Aggregate
    |
    v
Context Package Aggregate
    |
    v
Reasoning Aggregate
    |
    v
Execution Plan Aggregate
    |
    v
Approval Aggregate
    |
    v
Workflow Aggregate
    |
    v
Execution Aggregate
    |
    v
Tool Invocation Aggregate
```

Application Services coordinate the transitions.

Each Aggregate preserves its own history and invariants.

---

# 46. Task-to-Workflow Relationship

A Task may have:

* zero or more Context Packages
* zero or more Reasoning Operations
* zero or more Plan versions
* zero or more Workflows
* one active preferred Plan
* one or more historical Workflows

A Workflow belongs to:

* one Task
* one approved Plan version

A Task may require replanning and a new Workflow after failure or scope change.

---

# 47. Plan-to-Workflow Relationship

The Plan is a proposal.

The Workflow is an executable runtime structure.

```text id="dom005"
Execution Plan
    |
    | Instantiate
    v
Workflow
```

Rules:

* Plan Step identity maps to Workflow Step identity.
* Plan remains immutable after approval.
* Workflow runtime state does not mutate the Plan.
* Workflow recovery does not rewrite the Plan.
* material replanning creates a new Plan version.
* a new Plan may create a replacement Workflow.

---

# 48. Workflow-to-Execution Relationship

A Workflow Step may have:

* zero Executions before dispatch
* one active Execution
* multiple historical Executions when recovery or re-execution is allowed

An Execution may have:

* one or more Attempts
* one or more Tool Invocations across Attempts

The Workflow owns Step outcome.

The Execution owns attempt outcome.

The Tool Invocation owns Tool operation outcome.

---

# 49. Capability-to-Tool Relationship

A Plan Step references a Capability.

A Workflow Step preserves the Capability requirement.

The Tool Host resolves the Capability to a Tool.

```text id="dom006"
Plan Step
    |
    | Capability
    v
Workflow Step
    |
    v
Execution
    |
    | Resolve
    v
Tool Registration
    |
    v
Tool Invocation
```

The Plan does not depend on:

* Tool class
* executable path
* remote endpoint
* SDK type
* operating system process

---

# 50. Reasoning-to-Planning Relationship

The Planner consumes:

* Task
* validated Reasoning result
* Capability Catalog
* policy
* constraints
* previous failure evidence where relevant

The Planner does not consume unvalidated raw model output as an approved Plan.

---

# 51. Context-to-Reasoning Relationship

A Reasoning Operation references one immutable Context Package version.

A retry may:

* reuse the same Context Package
* use a newly built Context Package
* use a provider-specific Disclosure Package

The exact source relationship is preserved.

---

# 52. Local-to-Frontier Relationship

```text id="dom007"
Local Reasoning
    |
    +--> Success
    |
    +--> Eligible Failure
            |
            v
       Escalation
            |
            v
       Approval
            |
            v
       Disclosure Package
            |
            v
       Frontier Reasoning
```

Frontier is not an automatic second attempt without policy.

---

# 53. Memory-to-Knowledge Relationship

```text id="dom008"
Memory Entry
    |
    | Candidate Selection
    v
Knowledge Candidate
    |
    | Validation and Approval
    v
Knowledge Entry
```

Rules:

* Memory remains non-authoritative.
* source provenance is preserved.
* AI-generated summary is marked as derived.
* Knowledge approval is explicit.
* original source remains linked.
* rejected candidate does not become Knowledge.

---

# 54. External-System Boundary

External systems include:

* AI providers
* Git
* GitHub
* Visual Studio
* PowerPoint
* operating system
* Build System
* MCP servers
* package registries
* remote Tool Workers
* secret providers

The Domain represents:

* request intent
* invocation identity
* result
* external reference
* failure
* uncertainty
* verification

The Domain does not embed external SDK models.

---

# 55. Anti-Corruption Layers

Adapters translate between external models and Agent09 Domain concepts.

Examples:

* Git exit code to Tool Result
* GitHub API response to Remote Branch Reference
* provider response to Model Invocation Result
* PowerPoint automation result to Presentation Operation Result
* MCP Tool descriptor to Agent09 Capability Descriptor
* database row to Aggregate state

External terminology does not redefine ubiquitous language.

---

# 56. Failure Model

Domain failures may be classified as:

* Validation Failure
* Authorization Failure
* Approval Required
* Policy Rejection
* Dependency Unavailable
* Transient Failure
* Permanent Failure
* Timeout
* Cancellation
* Conflict
* Resource Exhaustion
* Invalid Output
* External State Unknown
* Recovery Required
* Human Review Required

---

# 57. Failure Rules

* Failure category is explicit.
* failure is not cancellation.
* timeout is not always failure.
* policy rejection is not infrastructure failure.
* approval rejection is not failure.
* unknown state is not failure or success.
* retry depends on failure category and idempotency.
* recovery preserves attempt history.
* terminal failure includes evidence.

---

# 58. Retry Model

Retry is governed by:

* failure category
* operation idempotency
* retry count
* delay
* external-state certainty
* policy
* resource availability
* Human approval
* cancellation state

Retry creates a new Attempt.

Retry does not erase previous failure.

---

# 59. Recovery Model

Recovery may:

* retry
* resume
* compensate
* verify external state
* replan
* suspend
* request Human review
* cancel remaining work
* replace Tool
* replace provider

Recovery is a Domain decision, not a hidden Infrastructure behavior.

---

# 60. Idempotency Model

Operations are classified as:

* idempotent
* conditionally idempotent
* non-idempotent
* unknown

Examples:

| Operation              | Typical Classification   |
| ---------------------- | ------------------------ |
| Read repository status | Idempotent               |
| Retrieve document      | Idempotent               |
| Build Context Package  | Conditionally idempotent |
| Run build              | Conditionally idempotent |
| Capture screenshot     | Usually idempotent       |
| Compare images         | Idempotent               |
| Create Git commit      | Non-idempotent           |
| Push Git branch        | Non-idempotent           |
| Delete file            | Non-idempotent           |
| Publish externally     | Non-idempotent           |

The Domain stores idempotency information required for retry decisions.

---

# 61. Time Model

Time-dependent Domain concepts include:

* creation
* activation
* completion
* timeout
* expiration
* approval validity
* retry schedule
* Memory expiry
* Knowledge approval
* retention
* health freshness

Domain logic should use an abstract clock.

Tests should use a deterministic clock.

---

# 62. Identity Model

Identifiers should be:

* stable
* unique in their scope
* opaque to Domain logic
* serializable
* comparable
* safe for logging
* independent of database identity

Principal identifiers include:

* Task ID
* Context Package ID
* Reasoning Operation ID
* Model Invocation ID
* Escalation ID
* Plan ID
* Approval ID
* Workflow ID
* Workflow Step ID
* Execution ID
* Attempt ID
* Tool ID
* Tool Invocation ID
* Memory Entry ID
* Knowledge Entry ID
* Artifact ID
* Extension ID
* Worker ID

---

# 63. Version Model

Versions apply to:

* mutable Aggregates
* Plan
* Context Package
* Knowledge
* extension
* Tool
* capability
* Event schema
* external protocol
* Configuration
* artifact

Version meaning must remain explicit.

A concurrency version is not the same as a document or contract version.

---

# 64. Security in the Domain

Security-relevant Domain concepts include:

* Human identity
* approval
* authorization decision
* trust
* permission
* classification
* disclosure scope
* protected branch
* secret reference
* audit reference
* policy decision
* external-state verification

The Domain does not store plaintext secrets.

---

# 65. Authorization Boundary

Authorization occurs before privileged state changes or external operations.

Examples:

* Task cancellation
* Plan approval
* protected branch commit
* Git push
* file overwrite
* PowerPoint overwrite
* Frontier disclosure
* extension activation
* Knowledge approval
* remote Tool invocation

Authorization is not delegated to AI or Tools.

---

# 66. Human Authority Model

Human authority applies to:

* original intent
* approval
* rejection
* cancellation
* review
* security override where policy permits
* final acceptance
* Knowledge authority

A Human decision is represented explicitly and auditable.

Human authority does not remove technical validation.

---

# 67. Domain Policy Overview

Potential Domain policies include:

* Task Activation Policy
* Task Completion Policy
* Context Inclusion Policy
* Context Disclosure Policy
* Local Retry Policy
* Escalation Policy
* Plan Approval Policy
* Workflow Readiness Policy
* Retry Policy
* Recovery Policy
* Capability Resolution Policy
* Tool Trust Policy
* Knowledge Promotion Policy
* Retention Policy
* Protected Branch Policy

---

# 68. Policy Rules

Policies should:

* be explicit
* be deterministic where practical
* consume Domain inputs
* return a decision and rationale
* preserve policy version
* avoid direct I/O
* remain testable
* not grant themselves authority
* not hide Human approval requirements

---

# 69. Domain Eventual Consistency

Cross-Aggregate projections may be eventually consistent.

Examples:

* dashboard progress
* search index
* Tool health view
* Task summary
* Workflow analytics
* Knowledge search
* artifact index

Authoritative Aggregate state remains the source of truth.

---

# 70. Transaction Boundaries

A transaction should normally cover:

* one Aggregate mutation
* transition record
* outbox Event where required

Examples:

```text id="dom009"
Update Workflow State
+
Append Workflow Transition
+
Store Outbox Event
```

Cross-Aggregate workflows use coordination rather than one distributed transaction.

---

# 71. Concurrency

Concurrency risks include:

* two Task updates
* duplicate Workflow dispatch
* duplicate Tool invocation
* concurrent repository writes
* duplicate approval decision
* concurrent Knowledge approval
* competing recovery processes

Controls include:

* Aggregate version
* optimistic concurrency
* idempotency key
* lease
* repository lock
* Workflow ownership
* duplicate detection

---

# 72. Repository Concurrency

The Domain recognizes repository workspace coordination.

Possible rules:

* one write Execution per workspace
* parallel reads allowed
* separate worktree for parallel writes
* branch-level lock
* explicit Human-owned dirty worktree protection
* stale workspace verification

Repository locking belongs to Application and Tool coordination, but the requirement originates in Domain policy.

---

# 73. External-State Verification

External-state verification may inspect:

* Git HEAD
* remote branch hash
* file hash
* artifact hash
* process state
* application document state
* provider request status
* remote Worker operation ID

Verification produces a Domain classification:

* ConfirmedSucceeded
* ConfirmedFailed
* NotStarted
* StillRunning
* Unknown
* Inconsistent

---

# 74. Domain Integrity

Domain integrity is preserved through:

* invariants
* validation
* versioning
* immutable history
* content hashes
* approval binding
* provenance
* external references
* state transition rules
* controlled commands
* architecture tests

---

# 75. Domain Validation

Validation occurs at multiple levels.

## 75.1 Value Object Validation

Examples:

* nonempty identifier
* valid classification
* positive timeout
* normalized path reference
* valid hash format

## 75.2 Entity Validation

Examples:

* valid state transition
* valid attempt number
* valid approval decision

## 75.3 Aggregate Validation

Examples:

* no Task relationship cycle
* no Plan dependency cycle
* Workflow completion requirements
* Knowledge provenance requirements

## 75.4 Cross-Aggregate Validation

Application Service examples:

* Plan belongs to Task
* approval matches Plan version
* Workflow references approved Plan
* Execution belongs to Workflow Step
* Tool capability satisfies Execution requirement

---

# 76. Domain Fact vs Observation

Agent09 distinguishes:

* Domain fact
* external observation
* derived projection
* Human assertion
* AI suggestion
* Tool report

Examples:

* `TaskCompleted` is a Domain fact after Domain acceptance.
* `git push` command exit code is a Tool observation.
* remote branch hash is an external observation.
* model response is an AI suggestion.
* progress percentage is a derived projection.
* Human approval is a Human decision.

---

# 77. Domain Result Acceptance

A result is accepted only after relevant validation.

Examples:

* model output passes reasoning validation.
* Build result includes expected output.
* Git commit includes expected tree or file changes.
* push result matches remote commit.
* screenshot exists and is classified.
* image comparison produces valid difference result.
* Knowledge Candidate has provenance and approval.

Acceptance logic belongs to the owning Domain or Application boundary.

---

# 78. Domain Boundary with Infrastructure

The Domain may depend on abstractions for:

* repositories
* clock
* identifier generation
* policy lookup
* capability catalog
* authorization decision
* Event publication intent

The Domain does not depend on:

* database SDK
* HTTP client
* Git library
* OpenAI SDK
* llama.cpp protocol
* PowerPoint COM
* Visual Studio API
* MCP SDK
* filesystem API
* logging provider

---

# 79. Domain Boundary with Presentation

Presentation may:

* submit commands
* perform queries
* display state
* display progress
* request approval
* display errors
* request cancellation

Presentation may not:

* mutate Aggregate state directly
* call Tool directly
* access storage directly
* grant itself approval
* bypass authorization
* interpret model output as executed work

---

# 80. Domain Boundary with AI

AI may propose:

* analysis
* decomposition
* Plan
* explanation
* code
* recovery suggestion
* Knowledge Candidate

AI may not authoritatively:

* change Task state
* approve Plan
* invoke Tool
* grant authorization
* create Knowledge authority
* mark Workflow complete
* verify external state without evidence

---

# 81. Domain Boundary with Tools

Tools may:

* inspect
* execute
* generate output
* return artifacts
* return external references
* report progress
* report failure

Tools may not:

* decide Task completion
* modify Workflow state
* approve retry
* approve escalation
* promote Knowledge
* invoke another Tool directly
* bypass permission

---

# 82. Domain Boundary with Events

Events may trigger Application reactions.

Events do not:

* mutate Aggregate state by themselves
* grant permission
* guarantee subscriber completion
* replace Commands
* replace authoritative state

A subscriber converts an Event into a new authorized Command where appropriate.

---

# 83. Aggregate Persistence

Aggregate persistence must preserve:

* current state
* version
* transition history
* external references
* classification
* correlation
* timestamps

Persistence implementation is replaceable.

Aggregate repositories belong to ports defined inward and implemented outward.

---

# 84. Event Sourcing Position

Agent09 does not require full event sourcing for all Aggregates.

The architecture requires:

* durable current state
* immutable transition history
* Domain Events
* auditability
* recovery evidence

An ADR is required before adopting full event sourcing as a global pattern.

---

# 85. Soft Deletion and Tombstones

Where deletion is permitted, Domain state may use:

* deleted state
* tombstone
* retention marker
* anonymized record
* unavailable source marker

Deletion must not silently break traceability.

---

# 86. Domain Auditability

The Domain must preserve sufficient evidence to answer:

* Who requested the Task?
* What was the original intent?
* Which Context was used?
* Which model was invoked?
* Why was Frontier used?
* What was disclosed?
* Which Plan was approved?
* Who approved it?
* Which Workflow executed?
* Which Tool was used?
* What external side effects occurred?
* How was success verified?
* What was stored in Memory?
* What became Knowledge?
* What failed and why?
* What recovery occurred?

---

# 87. Domain Observability

Domain observability includes:

* state changes
* transition reasons
* active Workflows
* waiting approvals
* blocked Steps
* retry count
* cancellation intent
* escalation state
* Tool availability
* unknown external states
* Knowledge candidate backlog

Observability projections do not replace Aggregate state.

---

# 88. Domain Testability

The Domain should be testable using:

* deterministic clock
* deterministic identifiers
* in-memory repositories
* fake capability catalog
* fake authorization
* fake policy
* fake Event collector
* no external AI
* no external Tool
* no network
* no real filesystem

Core invariants should be verified without Infrastructure.

---

# 89. Domain Test Categories

## 89.1 Value Object Tests

Validate creation and equality.

## 89.2 Entity Tests

Validate lifecycle and state transitions.

## 89.3 Aggregate Tests

Validate invariants and Events.

## 89.4 Domain Service Tests

Validate deterministic policy decisions.

## 89.5 Application Coordination Tests

Validate cross-Aggregate orchestration using fakes.

## 89.6 Architecture Tests

Validate dependency boundaries and prohibited references.

---

# 90. Domain Extension Rules

Extensions may provide implementations for:

* Tools
* AI providers
* Context sources
* storage
* Event subscribers
* Knowledge indexes
* Memory stores
* presentation
* authentication
* observability

Extensions may not redefine:

* Task meaning
* Workflow ownership
* Execution ownership
* approval meaning
* Human authority
* security invariants
* Knowledge authority
* Tool isolation

A new Domain concept requires an Architecture or Domain change, not merely an extension descriptor.

---

# 91. Domain Evolution

Domain evolution may include:

* new Task relationship
* new Workflow policy
* new Execution recovery state
* new Tool capability semantics
* new Knowledge type
* new Event
* new approval category

Material Domain changes require:

* updated Domain document
* compatibility analysis
* migration analysis
* Event versioning
* API impact review
* tests
* ADR when architectural

---

# 92. Compatibility

Compatibility concerns include:

* persisted Aggregate state
* Event schemas
* command contracts
* query models
* extension contracts
* Knowledge versions
* artifact formats
* policy versions

Breaking Domain changes require explicit version and migration strategy.

---

# 93. Domain Constraints

1. Human intent is preserved.
2. Human authority remains final.
3. every authoritative state has one owner.
4. cross-Aggregate mutation uses coordination.
5. AI output is untrusted.
6. Tool output is untrusted.
7. external content is untrusted.
8. Plan references capabilities, not Tool implementations.
9. Workflow references one Plan version.
10. Execution belongs to one Workflow Step.
11. Tool Invocation belongs to one Execution Attempt.
12. Memory is not Knowledge.
13. Knowledge requires provenance and authority.
14. approval is scope-bound.
15. protected branch policy is preserved.
16. Frontier disclosure is explicit.
17. secrets remain outside normal Domain data.
18. terminal history is immutable.
19. unknown external state is explicit.
20. documentation is authoritative.

---

# 94. Domain Invariants

The following invariants are mandatory across the Agent09 Domain.

1. No model owns Task, Workflow, Execution, approval, or Knowledge state.
2. No Tool mutates Core state directly.
3. No Tool invokes another Tool directly.
4. No Plan binds to a concrete Tool implementation.
5. No Workflow executes an unapproved materially changed Plan.
6. No retry erases previous Attempt history.
7. No non-idempotent unknown operation retries blindly.
8. No approval transfers to a different scope.
9. No Context Package loses source provenance.
10. No secret enters normal Domain records.
11. No Memory entry becomes Knowledge automatically.
12. No derived index becomes authoritative.
13. No external success is accepted without required verification.
14. No cancelled operation is reported as failed solely because it was cancelled.
15. No rejected approval is reported as infrastructure failure.
16. No stale Aggregate mutation overwrites current state.
17. No Event transfers ownership.
18. No extension redefines Core invariants.
19. No code silently overrides approved Domain documentation.
20. Human authority remains final.

---

# 95. Initial Domain Baseline

The first implementation should support:

* Task Aggregate
* Context Package Aggregate
* Reasoning Aggregate
* Escalation Aggregate
* Execution Plan Aggregate
* Approval Aggregate
* Workflow Aggregate
* Execution Aggregate
* Tool Registration Aggregate
* Tool Invocation Aggregate
* Memory Entry
* Knowledge Entry
* Artifact
* Domain Events
* explicit state transitions
* optimistic concurrency
* immutable history
* Local First reasoning
* Frontier disclosure
* Human approval
* capability-oriented planning
* retry and recovery
* external-state verification
* Knowledge promotion

---

# 96. Domain Evolution Phases

## Phase 1: Core Lifecycle

* Task
* Context
* Reasoning
* Plan
* Workflow
* Execution
* Tool Invocation

## Phase 2: Recovery and Governance

* approval
* retry
* cancellation
* external-state verification
* audit
* Knowledge candidates

## Phase 3: Extension and Distribution

* remote Tool Workers
* richer capability resolution
* durable Event transport
* distributed scheduling
* stronger multi-user authorization

## Phase 4: Advanced Knowledge and Policy

* richer Knowledge relations
* policy versioning
* automated validation
* organization-specific governance
* advanced provenance

Each phase preserves existing ownership and invariants.

---

# 97. Detailed Domain Document Map

## `0310-TaskModel.md`

Defines:

* Task Aggregate
* Task states
* relationships
* constraints
* acceptance criteria
* cancellation
* completion

## `0320-WorkflowModel.md`

Defines:

* Workflow Aggregate
* Workflow Step
* dependencies
* scheduling
* approval waits
* recovery
* Workflow completion

## `0330-ExecutionModel.md`

Defines:

* Execution Aggregate
* Execution Attempt
* retry
* timeout
* cancellation
* result acceptance
* external-state uncertainty

## `0340-ToolModel.md`

Defines:

* Tool identity
* capability
* registration
* lifecycle
* health
* Tool Invocation
* isolation
* permission

## `0350-AgentModel.md`

Defines:

* Reasoning Operation
* Model Invocation
* Local AI
* Frontier AI
* Escalation
* provider policy
* reasoning validation

## `0360-KnowledgeModel.md`

Defines:

* Memory
* Knowledge
* Knowledge Candidate
* provenance
* authority
* version
* supersession
* retrieval

## `0370-EventModel.md`

Defines:

* Domain Events
* Event envelope
* correlation
* causation
* compatibility
* delivery assumptions
* subscriber rules

---

# 98. Example Domain Flow: Code Change

```text id="dom010"
Human creates Task
    |
    v
Task becomes Active
    |
    v
Context Package is built
    |
    v
Reasoning Operation succeeds
    |
    v
Execution Plan is created
    |
    v
Plan is approved
    |
    v
Workflow is started
    |
    v
Execution invokes File and Build capabilities
    |
    v
Git Tool creates commit
    |
    v
Remote state is verified after push
    |
    v
Workflow completes
    |
    v
Task completes
```

---

# 99. Example Domain Flow: Local Failure and Frontier Escalation

```text id="dom011"
Reasoning Operation
    |
    v
Local Model Invocation 1 Failed
    |
    v
Local Model Invocation 2 Failed
    |
    v
Escalation Eligibility Confirmed
    |
    v
Approval Requested
    |
    v
Disclosure Package Approved
    |
    v
Frontier Model Invocation
    |
    v
Validated Reasoning Result
```

---

# 100. Example Domain Flow: PowerPoint Validation

```text id="dom012"
Task
    |
    v
Execution Plan
    |
    +--> Open Presentation Capability
    +--> Navigate Slide Capability
    +--> Capture Screenshot Capability
    +--> Compare Image Capability
    +--> Close Presentation Capability
    |
    v
Workflow
    |
    v
Multiple Executions
    |
    v
Multiple Tool Invocations
    |
    v
Comparison Result
    |
    v
Human Review or Workflow Completion
```

Tools remain isolated and do not call one another directly.

---

# 101. Example Domain Flow: Unknown Git Push

```text id="dom013"
Git Push Tool Invocation
    |
    v
Network Connection Lost
    |
    v
Tool Invocation State = Unknown
    |
    v
Execution Suspended
    |
    v
Remote Branch Inspection
    |
    +--> Expected Commit Found
    |       |
    |       v
    |   ConfirmedSucceeded
    |
    +--> Expected Commit Missing
            |
            v
        Retry Evaluation
```

---

# 102. Out of Scope

This document does not select:

* Aggregate implementation framework
* ORM
* event-sourcing framework
* CQRS library
* mediator library
* validation library
* identifier format
* database
* Event Bus technology
* serialization library
* state-machine library
* workflow framework
* rules engine
* policy language
* dependency-injection container
* exact namespace structure

Those decisions belong to Specification, Development, or ADR documents.

---

# 103. Traceability

## 103.1 Derived From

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

## 103.2 Referenced By

* `docs/03-Domain/0310-TaskModel.md`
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
* Domain implementation
* Application Services
* persistence models
* Domain tests
* architecture tests

---

# 104. References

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
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
