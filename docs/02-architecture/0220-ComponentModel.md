# 0220-ComponentModel.md

---

# Document Metadata

| Field        | Value                                     |
| ------------ | ----------------------------------------- |
| Document     | Component Model                           |
| Document ID  | ARC-0220                                  |
| Version      | 1.0.0                                     |
| Status       | Draft                                     |
| Owner        | Agent09 Architecture Team                 |
| Depends On   | `0001-Vision.md`, `0210-SystemContext.md` |
| Last Updated | 2026-07-29                                |

---

# 1. Purpose

This document defines the internal component model of Agent09.

It establishes the purpose, responsibilities, ownership, inputs, outputs, dependencies, collaboration rules, lifecycle expectations, failure boundaries, extension points, performance considerations, and security considerations of the core Agent09 components.

The Component Model is the architectural basis for later Domain, Specification, API, and implementation documents.

---

# 2. Scope

This document defines:

* Core Agent09 components
* Component responsibilities
* Component-owned state
* Component inputs and outputs
* Component dependencies
* Component collaboration rules
* Published and consumed events
* Extension points
* Lifecycle expectations
* Failure strategies
* Performance considerations
* Security considerations

This document does not define:

* Concrete implementation classes
* Public API signatures
* Storage schemas
* Prompt templates
* Model-specific algorithms
* Tool-specific protocols
* Workflow definitions
* Deployment topology
* User interface design

Those concerns are defined in their respective Architecture, Domain, Specification, API, and Development documents.

---

# 3. Architectural Principles

The Agent09 Component Model follows these principles.

## 3.1 Human Authority Is Final

Humans define goals, approve significant decisions, authorize privileged actions, and retain final responsibility for engineering outcomes.

AI-generated reasoning, plans, and execution results are advisory or provisional until accepted according to the applicable approval policy.

## 3.2 Tasks Organize Work

A Task represents an engineering objective.

The Task Manager owns Task identity, hierarchy, priority, status, and cancellation intent.

A Task does not directly execute Tools or invoke AI models.

## 3.3 Context Prepares Information

The Context Manager prepares the information required for reasoning and planning.

It retrieves relevant project material, applies access and relevance policies, manages token budgets, and produces traceable Context Packages.

## 3.4 Reasoning Uses AI

The Reasoning Engine is the only core component responsible for model selection, prompt construction, Local or Frontier model invocation, response validation, retry, and escalation.

Other components do not call AI providers directly.

## 3.5 Planning Defines the Plan

The Planner transforms a Task and validated reasoning results into an Execution Plan.

The Planner defines what should be executed but does not execute Tools.

## 3.6 Workflow Coordinates the Plan

The Workflow Engine coordinates the execution order, state transitions, branches, progress, recovery paths, and completion of an approved plan.

## 3.7 Execution Performs Approved Steps

The Execution Engine executes individual Workflow Steps under timeout, cancellation, retry, concurrency, authorization, and resource policies.

## 3.8 Tools Provide Concrete Capabilities

Tools provide concrete access to engineering systems such as Git, Build, Visual Studio, PowerPoint, Screenshot, Image Compare, and MCP.

Tools are registered and invoked only through the Tool Host.

Tools do not communicate directly with one another.

## 3.9 Memory Preserves Working Context

The Memory Manager preserves temporary and contextual information required during a session, Task, Workflow, or conversation.

Memory is not automatically authoritative.

## 3.10 Knowledge Preserves Engineering Assets

The Knowledge Manager preserves durable and governed engineering knowledge such as approved documents, ADRs, reusable patterns, lessons learned, and validated execution outcomes.

## 3.11 Events Reduce Coupling

Components publish events to communicate state changes and outcomes without exposing internal state or creating unnecessary direct dependencies.

## 3.12 Local First

Local AI providers are the default execution path.

Frontier providers are used only when an approved escalation policy permits or requires escalation.

## 3.13 Documentation Is Authoritative

Approved architecture and specification documents define expected behavior.

Implementation code must conform to the approved documentation.

---

# 4. High-Level Component Model

```text
Human Intent
    |
    v
Agent09 Host
    |
    v
Task Manager
    |
    v
Context Manager
    |
    v
Reasoning Engine
    |
    v
Planner
    |
    v
Workflow Engine
    |
    v
Execution Engine
    |
    v
Tool Host
    |
    v
Tools / External Systems
    |
    v
Execution Results
    |
    +--------------------+
    |                    |
    v                    v
Memory Manager     Knowledge Manager
    |                    |
    +----------+---------+
               |
               v
          Human Review
```

The following components provide cross-cutting runtime services:

```text
Configuration
Logging
Event Bus
```

The Agent09 Host composes these components into a single operating environment.

---

# 5. Component Summary

| Component         | Primary Responsibility                                             |
| ----------------- | ------------------------------------------------------------------ |
| Agent09 Host      | Application composition and lifecycle                              |
| Task Manager      | Task identity, hierarchy, priority, and state                      |
| Context Manager   | Context collection, selection, compression, and budgeting          |
| Reasoning Engine  | AI provider routing, invocation, validation, retry, and escalation |
| Planner           | Execution Plan creation and validation                             |
| Workflow Engine   | Workflow coordination and state transitions                        |
| Execution Engine  | Workflow Step execution and execution policy enforcement           |
| Tool Host         | Tool registration, capability discovery, lifecycle, and invocation |
| Knowledge Manager | Durable engineering knowledge                                      |
| Memory Manager    | Working, session, conversation, and Task memory                    |
| Event Bus         | Event publication, routing, and delivery                           |
| Configuration     | Validated runtime settings and secret abstraction                  |
| Logging           | Logs, traces, metrics, diagnostics, and audit records              |

---

# 6. Agent09 Host

## 6.1 Purpose

The Agent09 Host composes and operates the Agent09 application.

It is the application entry point and composition root.

## 6.2 Responsibilities

* Start the Agent09 process
* Load and validate Configuration
* Initialize Logging
* Initialize the Event Bus
* Register core components
* Register infrastructure adapters
* Initialize the Tool Host
* Coordinate startup ordering
* Expose application readiness
* Coordinate graceful shutdown
* Dispose components in the correct order

## 6.3 Owns

* Application lifecycle
* Dependency Injection container
* Component composition
* Startup sequence
* Shutdown sequence
* Application readiness state

## 6.4 Inputs

* Command-line arguments
* Environment variables
* Configuration files
* Host environment
* Startup commands
* Shutdown signals

## 6.5 Outputs

* Initialized Agent09 runtime
* Readiness status
* Lifecycle notifications
* Startup validation results
* Shutdown results

## 6.6 Dependencies

* Configuration
* Logging
* Event Bus
* Public component contracts
* Hosting adapters

## 6.7 Used By

* Command-line interfaces
* Desktop interfaces
* Service hosts
* MCP hosts
* Future external entry points

## 6.8 Published Events

* `ApplicationStarting`
* `ApplicationStarted`
* `ApplicationReady`
* `ApplicationStopping`
* `ApplicationStopped`
* `ApplicationStartupFailed`

## 6.9 Consumed Events

The Agent09 Host may consume critical runtime health events that require application-level shutdown or degraded operation.

## 6.10 Extension Points

* Host adapters
* Service registration modules
* Startup validators
* Shutdown coordinators
* Health check providers

## 6.11 Lifecycle

One Agent09 Host instance exists per running Agent09 process.

It is created first and disposed last, except for the minimum bootstrap Logging infrastructure.

## 6.12 Failure Strategy

The Host fails fast when:

* Required Configuration is invalid
* Required components cannot be composed
* Critical infrastructure cannot initialize
* Security policies cannot be loaded

For runtime failures, the Host attempts an orderly shutdown and preserves diagnostic information.

## 6.13 Performance Considerations

* Startup work must be bounded.
* Nonessential initialization may be deferred.
* Tool discovery should support caching.
* Health checks must not block the main runtime indefinitely.

## 6.14 Security Considerations

* The Host establishes runtime trust boundaries.
* Secrets must not be exposed through startup diagnostics.
* Privileged adapters must be registered explicitly.
* Host-level permissions must follow least privilege.

## 6.15 Related Documents

* `0210-SystemContext.md`
* `0270-DeploymentArchitecture.md`
* `0290-SecurityArchitecture.md`

---

# 7. Task Manager

## 7.1 Purpose

The Task Manager represents and governs user-directed engineering work.

A Task expresses what must be achieved, not how it will be executed.

## 7.2 Responsibilities

* Create Tasks
* Assign Task identifiers
* Maintain Task metadata
* Maintain parent and child relationships
* Set and update priority
* Track Task status
* Record Task constraints
* Accept cancellation requests
* Validate Task state transitions
* Expose Task queries
* Associate Tasks with Workflows and execution history

The Task Manager does not:

* Invoke AI models
* Build Context Packages
* Create Execution Plans
* Execute Tools
* Coordinate Workflow Steps

## 7.3 Owns

* Task identity
* Task title and objective
* Task metadata
* Task hierarchy
* Task priority
* Task status
* Task cancellation intent
* Task timestamps
* Task relationship references

## 7.4 Inputs

* Human intent
* Task creation commands
* Task update commands
* Priority changes
* Cancellation requests
* Workflow completion reports
* Execution outcome summaries

## 7.5 Outputs

* Task records
* Task queries
* Task state changes
* Task hierarchy information
* Task cancellation signals
* Task status events

## 7.6 Dependencies

* Event Bus
* Logging
* Task persistence abstraction
* Authorization policy
* Clock abstraction

## 7.7 Used By

* Context Manager
* Planner
* Workflow Engine
* Memory Manager
* Human-facing interfaces
* Reporting components

## 7.8 Published Events

* `TaskCreated`
* `TaskUpdated`
* `TaskPrioritized`
* `TaskStarted`
* `TaskBlocked`
* `TaskCancelled`
* `TaskCompleted`
* `TaskFailed`

## 7.9 Consumed Events

* Workflow completion events
* Workflow failure events
* Execution cancellation events
* Human approval events

## 7.10 Extension Points

* Task classification policies
* Priority policies
* Task validation policies
* Task persistence adapters
* Task importers
* Task reporting adapters

## 7.11 Lifecycle

The Task Manager is an application-scoped service that manages multiple Task aggregates.

Each Task has an independent lifecycle defined in `0240-StateModel.md`.

## 7.12 Failure Strategy

* Invalid state transitions are rejected.
* The last valid Task state is preserved.
* Persistence conflicts are reported explicitly.
* A failure to update derived metadata must not corrupt core Task state.
* Cancellation is recorded even when downstream execution cannot stop immediately.

## 7.13 Performance Considerations

* Task queries must remain responsive under concurrent Workflows.
* Task hierarchy traversal must be bounded.
* Large histories should be retrieved using pagination or streaming.
* Task status changes should avoid unnecessary full-record rewrites.

## 7.14 Security Considerations

* Task creation and mutation require authorization.
* Sensitive Task metadata must respect project and user boundaries.
* Cancellation and priority changes must be auditable.
* Task input must be treated as untrusted until validated.

## 7.15 Related Documents

* `0310-TaskModel.md`
* `0240-StateModel.md`
* `0230-InteractionModel.md`

---

# 8. Context Manager

## 8.1 Purpose

The Context Manager assembles the information required for reasoning and planning.

It converts broad project state into a bounded, relevant, secure, and traceable Context Package.

## 8.2 Responsibilities

* Receive Context Requests
* Identify required context categories
* Retrieve project documents
* Retrieve relevant Knowledge
* Retrieve relevant Memory
* Retrieve repository and workspace context
* Rank information by relevance
* Remove duplicate information
* Apply access policies
* Apply token budgets
* Compress or summarize information when required
* Preserve source provenance
* Record omissions and truncation
* Produce Context Packages
* Estimate context size
* Validate required context availability

The Context Manager does not:

* Select AI models
* Invoke AI providers
* Generate Execution Plans
* Execute Tools
* Convert unapproved model output into Knowledge

## 8.3 Owns

* Context Request
* Context Package
* Context item selection
* Context provenance
* Relevance scores
* Token-budget allocation
* Compression decisions
* Context omission records
* Context preparation diagnostics

## 8.4 Inputs

* Task
* Project identity
* Repository state
* Requested context categories
* Model context limits
* Token budget
* Knowledge retrieval results
* Memory retrieval results
* Security policy
* Prior reasoning attempts
* Human-provided attachments

## 8.5 Outputs

* Context Package
* Context provenance map
* Token usage estimate
* Truncation report
* Missing-context report
* Context preparation failure

## 8.6 Dependencies

* Task Manager
* Knowledge Manager
* Memory Manager
* Configuration
* Logging
* Repository access abstraction
* Document retrieval abstraction
* Token estimator
* Security and access policy

## 8.7 Used By

* Reasoning Engine
* Planner
* Human review interfaces
* Future analysis components

## 8.8 Published Events

* `ContextPreparationStarted`
* `ContextSourceRetrieved`
* `ContextPrepared`
* `ContextCompressed`
* `ContextTruncated`
* `ContextSourceRejected`
* `ContextPreparationFailed`

## 8.9 Consumed Events

* `TaskCreated`
* `TaskUpdated`
* `KnowledgeUpdated`
* `MemoryExpired`
* `RepositoryChanged`

## 8.10 Extension Points

* Retrieval strategies
* Relevance rankers
* Context filters
* Context compressors
* Summarizers
* Token estimators
* Source adapters
* Security filters
* Prompt-injection detectors

## 8.11 Lifecycle

The Context Manager is application-scoped.

Each Context preparation operation is Task-scoped or reasoning-invocation-scoped.

Context Packages are immutable after creation.

## 8.12 Failure Strategy

* When optional sources are unavailable, the Context Manager may return a partial Context Package with explicit omissions.
* When required sources are unavailable, Context preparation fails.
* Compression failures must not silently remove required information.
* Source provenance must be retained even when content is summarized.
* Untrusted or unauthorized context is excluded and reported.
* Token-budget overflow must produce an explicit truncation or failure result.

## 8.13 Performance Considerations

* Retrieval must be bounded and cancellable.
* Context sources should be fetched concurrently where safe.
* Frequently used document indexes may be cached.
* Large files should be retrieved incrementally.
* Compression should occur only when required.
* Token estimation should happen before provider invocation.
* Context Package creation must support large-context local models without assuming unlimited capacity.

## 8.14 Security Considerations

* Access controls must be applied before content enters the Context Package.
* Secrets must be redacted or represented through secure references.
* Retrieved text must be treated as potentially hostile.
* Prompt-injection content must not override system policies.
* Source provenance must identify user input, repository files, Knowledge, Memory, and external content.
* Frontier escalation must disclose only approved context.

## 8.15 Related Documents

* `0260-DataArchitecture.md`
* `0290-SecurityArchitecture.md`
* `0360-KnowledgeModel.md`
* `0230-InteractionModel.md`

---

# 9. Reasoning Engine

## 9.1 Purpose

The Reasoning Engine provides model-independent AI reasoning for Agent09.

It is the exclusive architectural boundary for Local and Frontier AI provider access.

## 9.2 Responsibilities

* Receive Reasoning Requests
* Build provider-neutral reasoning instructions
* Construct provider-specific prompts
* Select an AI provider
* Prefer Local providers by default
* Evaluate provider capability requirements
* Invoke Local AI models
* Invoke Frontier AI models when escalation is approved
* Apply timeout and cancellation
* Validate model responses
* Normalize model output
* Detect malformed or incomplete results
* Retry eligible failures
* Track repeated Local failures
* Initiate Frontier escalation according to policy
* Record provider selection rationale
* Record escalation rationale
* Record model usage metadata
* Return structured Reasoning Results
* Preserve model uncertainty and validation failures

The Reasoning Engine does not:

* Own Tasks
* Own Context Packages
* Create final Execution Plans
* Execute Tools
* Approve privileged actions
* Convert raw model output directly into authoritative Knowledge

## 9.3 Owns

* Reasoning Request
* Provider selection decision
* Prompt construction record
* Model invocation record
* Reasoning attempt history
* Response validation result
* Normalized Reasoning Result
* Retry state
* Escalation decision
* Escalation rationale
* Provider usage metadata

## 9.4 Inputs

* Task objective
* Context Package
* Reasoning operation type
* Required model capabilities
* Local provider availability
* Frontier provider availability
* Token and latency budget
* Retry policy
* Escalation policy
* Security policy
* Previous reasoning attempts
* Human approval where required

## 9.5 Outputs

* Validated Reasoning Result
* Structured model response
* Provider selection report
* Validation errors
* Retry decision
* Escalation request
* Escalation result
* Reasoning failure

## 9.6 Dependencies

* Context Manager
* Configuration
* Logging
* Event Bus
* Memory Manager
* AI provider abstractions
* Prompt builder abstractions
* Output validators
* Retry policies
* Escalation policies
* Security policies
* Token and cost estimators

## 9.7 Used By

* Planner
* Approved reasoning Workflows
* Human-facing analysis interfaces
* Future review components

## 9.8 Published Events

* `ReasoningStarted`
* `ProviderSelected`
* `ModelInvocationStarted`
* `ModelInvocationCompleted`
* `ReasoningValidationFailed`
* `ReasoningRetryScheduled`
* `ReasoningCompleted`
* `ReasoningFailed`
* `EscalationRequested`
* `EscalationApproved`
* `EscalationRejected`
* `EscalationCompleted`

## 9.9 Consumed Events

* Context completion events
* Provider health events
* Configuration changes
* Human escalation approval events
* Cancellation events

## 9.10 Extension Points

* Local AI providers
* Frontier AI providers
* Prompt builders
* Response parsers
* Response validators
* Provider routing policies
* Retry policies
* Escalation policies
* Safety filters
* Cost policies
* Model capability descriptors

## 9.11 Lifecycle

The Reasoning Engine is application-scoped.

Each reasoning request creates one reasoning operation containing one or more model invocation attempts.

Provider sessions may be invocation-scoped, Task-scoped, or provider-managed according to the provider contract.

## 9.12 Local First Policy

The Reasoning Engine selects a Local provider unless one of the following applies:

* The required capability is unavailable locally.
* The problem is outside the approved Local model capability boundary.
* The same problem has failed through the configured Local retry limit.
* A security-sensitive decision requires an approved Frontier review.
* The user or project policy explicitly requires Frontier reasoning.
* A validated architecture escalation rule applies.

A default policy may allow escalation after three failed Local attempts for the same problem, but the exact limit belongs to Specification and Configuration documents.

## 9.13 Failure Strategy

* Provider failures are classified separately from invalid reasoning results.
* Retry is bounded.
* Retry must not repeat the same unchanged prompt indefinitely.
* Validation failures are preserved.
* Model uncertainty must not be converted into certainty.
* Local failures may trigger escalation only through explicit policy.
* Frontier failure is returned to the caller and does not silently fall back to unvalidated output.
* Partial results are marked as partial.
* Cancellation stops new attempts and requests cancellation of active provider calls.

## 9.14 Performance Considerations

* Token budgets must be enforced before invocation.
* Provider calls must support timeout and cancellation.
* Local provider concurrency must respect GPU and memory constraints.
* Frontier calls must respect cost and rate limits.
* Streaming may be used when supported.
* Repeated prompt prefixes may be cached where safe.
* Validation should be cheaper than unnecessary re-invocation.
* Model routing must consider latency, capability, privacy, and resource availability.

## 9.15 Security Considerations

* Secrets must not be embedded in prompts unless explicitly approved.
* Provider boundaries must be isolated.
* Frontier disclosure must follow project policy.
* Prompt and response logs must support redaction.
* Model output must be treated as untrusted input.
* Tool instructions in model output do not bypass Planner, Workflow, Execution, or approval policies.
* Provider credentials must be accessed through secret abstractions.
* Escalation reasons and disclosed context must be auditable.

## 9.16 Related Documents

* `0290-SecurityArchitecture.md`
* `0350-AgentModel.md`
* `0230-InteractionModel.md`
* `0240-StateModel.md`
* Future AI Provider Specification
* Future Escalation Specification

---

# 10. Planner

## 10.1 Purpose

The Planner transforms a Task, Context Package, and validated Reasoning Result into an Execution Plan.

## 10.2 Responsibilities

* Analyze the Task objective
* Decompose work into Plan Steps
* Define execution order
* Define dependencies
* Define conditions
* Define acceptance criteria
* Identify required Workflow capabilities
* Identify required Tool capabilities
* Identify approval boundaries
* Identify risks
* Record assumptions
* Validate plan completeness
* Revise plans when required
* Produce an immutable approved-plan candidate

The Planner does not:

* Invoke Tools
* Execute Workflow Steps
* Select AI providers directly
* Change Task state without the Task Manager
* Approve its own privileged actions

## 10.3 Owns

* Execution Plan
* Plan Step
* Step dependency graph
* Plan assumptions
* Plan risks
* Acceptance criteria
* Capability requirements
* Approval requirements
* Plan revision history

## 10.4 Inputs

* Task
* Context Package
* Reasoning Result
* Available Tool capabilities
* Available Workflow capabilities
* Project constraints
* Security policy
* Human instructions
* Prior plan feedback

## 10.5 Outputs

* Execution Plan
* Plan validation result
* Approval request
* Planning assumptions
* Planning blockers
* Planning failure
* Revised Execution Plan

## 10.6 Dependencies

* Task Manager
* Context Manager
* Reasoning Engine
* Tool capability catalog
* Event Bus
* Logging
* Planning policy
* Security policy

## 10.7 Used By

* Workflow Engine
* Human approval interfaces
* Reporting components

## 10.8 Published Events

* `PlanningStarted`
* `PlanCreated`
* `PlanValidationFailed`
* `PlanApprovalRequired`
* `PlanApproved`
* `PlanRejected`
* `PlanRevised`
* `PlanningFailed`

## 10.9 Consumed Events

* Task changes
* Reasoning completion
* Capability catalog changes
* Human approval decisions
* Workflow replanning requests

## 10.10 Extension Points

* Task decomposition strategies
* Plan validators
* Risk classifiers
* Acceptance-criteria generators
* Approval policies
* Capability selectors
* Plan optimization strategies

## 10.11 Lifecycle

The Planner is an application-scoped service.

Each planning operation is Task-scoped.

Execution Plans are immutable after approval. Replanning creates a new version.

## 10.12 Failure Strategy

* Missing required information produces an explicit blocker.
* Assumptions are recorded, not hidden.
* Invalid reasoning output is rejected.
* Unavailable Tool capabilities are reported.
* Cyclic Plan Step dependencies are rejected.
* Privileged steps without an approval policy are rejected.
* Replanning preserves the relationship to the previous plan version.

## 10.13 Performance Considerations

* Plan depth and step count must be bounded.
* Capability discovery should use cached descriptors.
* Planning should avoid unnecessary repeated model calls.
* Large plans should support incremental validation.
* Plan validation must remain deterministic where possible.

## 10.14 Security Considerations

* Destructive and privileged steps must be marked.
* External publishing actions require explicit policy.
* Plan content must not contain plaintext secrets.
* Tool capability selection must respect authorization.
* The Planner cannot reduce approval requirements established by policy.

## 10.15 Related Documents

* `0320-WorkflowModel.md`
* `0330-ExecutionModel.md`
* `0230-InteractionModel.md`
* `0240-StateModel.md`

---

# 11. Workflow Engine

## 11.1 Purpose

The Workflow Engine coordinates the execution flow of an approved Execution Plan.

## 11.2 Responsibilities

* Create Workflow instances
* Bind a Workflow to an approved Execution Plan
* Maintain Workflow state
* Maintain Workflow Step state
* Evaluate conditions
* Schedule eligible steps
* Coordinate sequential execution
* Coordinate parallel branches
* Pause and resume Workflows
* Propagate cancellation
* Track progress
* Receive execution results
* Select recovery paths
* Request replanning when required
* Produce terminal Workflow results

The Workflow Engine does not:

* Execute Tool calls directly
* Select AI providers
* Own Tool lifecycle
* Modify Task state directly
* Bypass required approval

## 11.3 Owns

* Workflow definition reference
* Workflow instance
* Workflow state
* Workflow Step state
* Step scheduling state
* Branch state
* Recovery position
* Workflow progress
* Workflow result

## 11.4 Inputs

* Approved Execution Plan
* Workflow start command
* Workflow pause command
* Workflow resume command
* Cancellation request
* Execution result
* Human approval result
* Recovery decision
* Replanning result

## 11.5 Outputs

* Step dispatch request
* Workflow progress
* Workflow state change
* Recovery request
* Replanning request
* Workflow completion result
* Workflow failure result

## 11.6 Dependencies

* Execution Engine
* Event Bus
* Logging
* Task Manager
* Workflow persistence abstraction
* Clock abstraction
* Workflow policy
* Approval service abstraction

## 11.7 Used By

* Agent09 Host
* Task coordination interfaces
* Human progress interfaces
* Reporting components

## 11.8 Published Events

* `WorkflowCreated`
* `WorkflowStarted`
* `WorkflowStepReady`
* `WorkflowStepStarted`
* `WorkflowStepCompleted`
* `WorkflowStepFailed`
* `WorkflowPaused`
* `WorkflowResumed`
* `WorkflowRecoveryRequested`
* `WorkflowReplanningRequested`
* `WorkflowCancelled`
* `WorkflowCompleted`
* `WorkflowFailed`

## 11.9 Consumed Events

* Execution completion
* Execution failure
* Execution cancellation
* Human approval
* Task cancellation
* Tool availability change
* Replanning completion

## 11.10 Extension Points

* Workflow definitions
* Condition evaluators
* Scheduling policies
* Branching policies
* Recovery policies
* Approval gates
* Persistence adapters
* Workflow visualizers

## 11.11 Lifecycle

The Workflow Engine is application-scoped.

Each Workflow instance is persistent and has an independent lifecycle.

A Workflow may outlive a process and resume from durable state when policy permits.

## 11.12 Failure Strategy

* State is persisted before externally visible transitions when required.
* Duplicate events must be handled idempotently.
* Failed steps are classified before recovery.
* Recovery actions follow explicit policy.
* Workflow failures do not erase completed-step history.
* Cancellation prevents new step dispatches.
* Uncertain Workflow state requires human review or controlled recovery.

## 11.13 Performance Considerations

* Step scheduling must use bounded concurrency.
* Long-running steps must not block the Workflow scheduler.
* Workflow state should support incremental persistence.
* Large Workflow histories should be paginated or streamed.
* Branch evaluation should avoid unnecessary global locking.

## 11.14 Security Considerations

* Only approved Execution Plans may start.
* Approval gates cannot be bypassed.
* Workflow state changes must be auditable.
* Recovery cannot increase privileges.
* Workflow ownership must be isolated by project and user.
* External event input must be authenticated and validated.

## 11.15 Related Documents

* `0320-WorkflowModel.md`
* `0240-StateModel.md`
* `0230-InteractionModel.md`

---

# 12. Execution Engine

## 12.1 Purpose

The Execution Engine executes individual Workflow Steps under runtime policy.

## 12.2 Responsibilities

* Receive Step dispatch requests
* Create Execution Contexts
* Resolve required Tool capabilities
* Request Tool invocation
* Apply timeout
* Apply cancellation
* Apply retry policy
* Control concurrency
* Track execution attempts
* Collect Tool results
* Normalize results
* Report progress
* Classify failures
* Return structured Step results
* Release runtime resources

The Execution Engine does not:

* Define Task objectives
* Build Context Packages
* Select AI providers
* Create Execution Plans
* Register Tools
* Change Workflow state directly

## 12.3 Owns

* Execution Context
* Execution identifier
* Execution attempt
* Timeout state
* Cancellation state
* Retry state
* Concurrency reservation
* Step result envelope
* Execution diagnostics

## 12.4 Inputs

* Workflow Step dispatch request
* Tool capability requirement
* Execution policy
* Timeout policy
* Retry policy
* Cancellation signal
* Security context
* Prior execution attempts

## 12.5 Outputs

* Tool invocation request
* Execution progress
* Execution attempt record
* Normalized Step result
* Timeout result
* Cancellation result
* Structured execution failure

## 12.6 Dependencies

* Tool Host
* Event Bus
* Logging
* Configuration
* Retry policy
* Timeout policy
* Concurrency controller
* Security policy
* Resource manager abstraction

## 12.7 Used By

* Workflow Engine

## 12.8 Published Events

* `ExecutionQueued`
* `ExecutionStarted`
* `ExecutionProgressed`
* `ExecutionRetryScheduled`
* `ExecutionTimedOut`
* `ExecutionCancelled`
* `ExecutionCompleted`
* `ExecutionFailed`

## 12.9 Consumed Events

* Workflow Step dispatch
* Cancellation signals
* Tool invocation progress
* Tool invocation completion
* Tool health changes
* Runtime shutdown signals

## 12.10 Extension Points

* Retry strategies
* Timeout policies
* Concurrency policies
* Result normalizers
* Resource controllers
* Execution interceptors
* Sandbox providers
* Failure classifiers

## 12.11 Lifecycle

The Execution Engine is application-scoped.

Each Workflow Step creates an Execution Context.

Each retry creates a new Execution Attempt within the same Execution Context.

## 12.12 Failure Strategy

* Failures are classified as transient, permanent, cancelled, timed out, policy-rejected, unavailable, or unknown.
* Retry is allowed only when policy permits.
* Non-idempotent operations are not retried unless explicitly designed for safe retry.
* Attempt history is preserved.
* Timeout and cancellation are distinguished.
* Tool failures are isolated and returned to the Workflow Engine.
* A failed execution is never reported as successful.

## 12.13 Performance Considerations

* Parallelism must be bounded.
* Execution queues must support backpressure.
* Progress should be streamed where practical.
* Resource reservations must be released promptly.
* Heavy local workloads must consider CPU, RAM, GPU, process, and filesystem limits.
* Tool output must support bounded buffering.

## 12.14 Security Considerations

* Tool invocation uses least privilege.
* Destructive operations require approved execution context.
* Filesystem and process access must be constrained.
* Execution input and Tool output must be validated.
* Security-sensitive commands must be auditable.
* Execution policies cannot be overridden by model output.

## 12.15 Related Documents

* `0330-ExecutionModel.md`
* `0240-StateModel.md`
* `0290-SecurityArchitecture.md`

---

# 13. Tool Host

## 13.1 Purpose

The Tool Host provides controlled and uniform access to concrete engineering capabilities.

## 13.2 Responsibilities

* Discover Tools
* Register Tools
* Validate Tool descriptors
* Maintain the Tool registry
* Maintain the capability catalog
* Resolve Tools by capability
* Initialize Tools
* Invoke Tools through stable contracts
* Track Tool health
* Manage Tool lifecycle
* Dispose Tools
* Isolate Tool failures
* Expose Tool metadata to the Planner
* Enforce Tool invocation policy

## 13.3 Owns

* Tool registry
* Tool descriptor
* Capability catalog
* Tool lifecycle state
* Tool health state
* Tool provider identity
* Tool invocation handle

## 13.4 Inputs

* Tool packages
* Tool descriptors
* Tool registration metadata
* Capability queries
* Invocation requests
* Tool configuration
* Security policy
* Health signals

## 13.5 Outputs

* Tool capability descriptors
* Tool resolution result
* Tool invocation handle
* Tool result
* Tool progress
* Tool health result
* Tool registration failure

## 13.6 Dependencies

* Tool contracts
* Configuration
* Logging
* Event Bus
* Security policy
* Tool discovery abstraction
* Sandbox abstraction
* Secret provider abstraction

## 13.7 Used By

* Execution Engine
* Planner through the capability catalog
* Agent09 Host
* Health monitoring components

## 13.8 Published Events

* `ToolDiscovered`
* `ToolRegistered`
* `ToolRegistrationFailed`
* `ToolAvailable`
* `ToolUnavailable`
* `ToolInvocationStarted`
* `ToolInvocationProgressed`
* `ToolInvocationCompleted`
* `ToolInvocationFailed`
* `ToolRemoved`

## 13.9 Consumed Events

* Configuration changes
* Runtime shutdown
* Tool health notifications
* External capability changes

## 13.10 Extension Points

* Tool providers
* Tool discovery mechanisms
* Tool protocol adapters
* MCP adapters
* Tool sandbox providers
* Capability resolvers
* Health check providers
* Tool authorization policies

## 13.11 Lifecycle

The Tool Host is application-scoped.

Individual Tools may be:

* Singleton
* Session-scoped
* Invocation-scoped
* Externally hosted

The Tool descriptor defines the supported lifecycle.

## 13.12 Failure Strategy

* Invalid Tools are rejected during registration.
* Tool failures are isolated.
* An unhealthy Tool is removed from normal resolution.
* Failure of one Tool does not stop unrelated Tools.
* Tool disposal failures are recorded.
* Tool invocation results preserve provider-specific diagnostics without exposing secrets.
* Tool availability changes are published.

## 13.13 Performance Considerations

* Capability metadata should be cached.
* Tool discovery should be incremental.
* Invocation must be asynchronous and cancellable.
* Large outputs should support streaming.
* Tool health checks must be bounded.
* Tool initialization should be lazy where appropriate.

## 13.14 Security Considerations

* Tool identity must be verified.
* Tool permissions must be explicit.
* Filesystem, process, network, and application access must be constrained.
* Tool input must be validated.
* Tool output must be treated as untrusted.
* Privileged Tool invocations require audit records.
* Secrets must be passed through secure references where possible.
* Third-party and MCP Tools must run within defined trust boundaries.

## 13.15 Related Documents

* `0340-ToolModel.md`
* `0280-ExtensionArchitecture.md`
* `0290-SecurityArchitecture.md`

---

# 14. Knowledge Manager

## 14.1 Purpose

The Knowledge Manager preserves and retrieves durable engineering knowledge.

Knowledge is governed, traceable, reusable, and intended to remain useful beyond a single session or Task.

## 14.2 Responsibilities

* Register authoritative documents
* Index architecture documents
* Index Domain and Specification documents
* Index ADRs
* Store approved lessons learned
* Store reusable engineering patterns
* Store validated execution outcomes
* Maintain source provenance
* Maintain Knowledge versions
* Apply retention policy
* Support semantic and structured retrieval
* Rank Knowledge results
* Detect stale or superseded entries
* Reject unapproved Knowledge capture
* Rebuild indexes when required

The Knowledge Manager does not:

* Treat all model output as Knowledge
* Replace authoritative source documents
* Own short-term conversation context
* Decide engineering approval by itself

## 14.3 Owns

* Knowledge entry
* Knowledge identifier
* Knowledge provenance
* Knowledge version
* Knowledge index
* Retrieval metadata
* Retention metadata
* Supersession relationship
* Knowledge capture status

## 14.4 Inputs

* Approved documents
* ADRs
* Validated execution outcomes
* Human-approved lessons
* Knowledge capture commands
* Retrieval queries
* Index rebuild commands
* Source change notifications

## 14.5 Outputs

* Ranked Knowledge results
* Source references
* Knowledge capture result
* Index status
* Staleness report
* Rejection reason
* Provenance information

## 14.6 Dependencies

* Durable storage abstraction
* Index abstraction
* Embedding provider abstraction
* Event Bus
* Logging
* Configuration
* Authorization policy
* Document source adapters

## 14.7 Used By

* Context Manager
* Planner
* Reasoning Engine
* Human-facing search
* Documentation processes
* Future reporting components

## 14.8 Published Events

* `KnowledgeCaptureRequested`
* `KnowledgeCaptured`
* `KnowledgeCaptureRejected`
* `KnowledgeUpdated`
* `KnowledgeSuperseded`
* `KnowledgeIndexed`
* `KnowledgeIndexFailed`
* `KnowledgeRetrievalCompleted`

## 14.9 Consumed Events

* Document changes
* ADR approval
* Validated Workflow completion
* Human Knowledge approval
* Repository changes
* Retention-policy changes

## 14.10 Extension Points

* Storage providers
* Index providers
* Embedding providers
* Ranking strategies
* Retention policies
* Document importers
* Knowledge validators
* Deduplication strategies
* Provenance adapters

## 14.11 Lifecycle

The Knowledge Manager is application-scoped and operates over durable project storage.

Knowledge entries remain available across processes, sessions, Tasks, and Workflows according to retention policy.

## 14.12 Failure Strategy

* Source material is preserved when indexing fails.
* Partial index state is visible.
* Failed ingestion is retryable.
* Unapproved content is rejected.
* Retrieval results identify stale indexes.
* Knowledge corruption must not overwrite authoritative source documents.
* Index rebuilds must support rollback or reconstruction from source.

## 14.13 Performance Considerations

* Indexing should be incremental.
* Retrieval must be bounded.
* Large documents should be chunked while preserving source references.
* Frequently accessed Knowledge may be cached.
* Embedding generation should support local providers.
* Index updates should not block unrelated retrieval operations.

## 14.14 Security Considerations

* Knowledge access must respect project and user permissions.
* Sensitive documents must remain access-controlled.
* Source provenance must be preserved.
* Unreviewed model output must not become authoritative Knowledge.
* External embedding providers require explicit disclosure policy.
* Knowledge deletion and retention requirements must be enforceable.

## 14.15 Related Documents

* `0360-KnowledgeModel.md`
* `0260-DataArchitecture.md`
* `0290-SecurityArchitecture.md`

---

# 15. Memory Manager

## 15.1 Purpose

The Memory Manager preserves working, session, conversation, and Task context required for ongoing execution.

Memory is contextual and operational. It is distinct from durable, governed Knowledge.

## 15.2 Responsibilities

* Store Working Memory
* Store Session Memory
* Store conversation context
* Store Task history
* Store Workflow progress summaries
* Store reasoning summaries
* Store recent execution results
* Retrieve Memory by scope
* Summarize large Memory collections
* Apply retention and expiry policies
* Delete Memory when required
* Isolate Memory by project, user, session, Task, and Workflow
* Link Memory records to source events
* Promote approved information to Knowledge through a governed process

The Memory Manager does not:

* Define authoritative architecture
* Replace Knowledge
* Approve promotion to Knowledge
* Own Task or Workflow state
* Select AI providers

## 15.3 Owns

* Memory entry
* Memory identifier
* Memory scope
* Memory summary
* Retention metadata
* Expiry metadata
* Source relationship
* Task and Workflow references
* Conversation references

## 15.4 Inputs

* Conversation messages
* Task updates
* Workflow progress
* Execution results
* Reasoning summaries
* Human notes
* Memory retrieval queries
* Retention commands
* Deletion commands
* Knowledge promotion requests

## 15.5 Outputs

* Scoped Memory results
* Memory summary
* Recent history
* Expiry result
* Deletion result
* Promotion candidate
* Memory retrieval diagnostics

## 15.6 Dependencies

* Memory storage abstraction
* Event Bus
* Logging
* Configuration
* Task identifiers
* Workflow identifiers
* Session identifiers
* Summarizer abstraction
* Retention policy
* Authorization policy

## 15.7 Used By

* Context Manager
* Reasoning Engine
* Task Manager
* Human-facing session interfaces
* Workflow reporting
* Knowledge capture process

## 15.8 Published Events

* `MemoryStored`
* `MemoryUpdated`
* `MemorySummarized`
* `MemoryExpired`
* `MemoryDeleted`
* `MemoryRetrieved`
* `MemoryPromotionRequested`

## 15.9 Consumed Events

* Task state changes
* Workflow progress
* Execution completion
* Reasoning completion
* Session termination
* Retention-policy changes
* Human deletion requests

## 15.10 Extension Points

* Memory stores
* Summarizers
* Retention policies
* Relevance strategies
* Scope resolvers
* Redaction providers
* Memory compaction strategies
* Knowledge promotion adapters

## 15.11 Lifecycle

The Memory Manager is application-scoped.

Memory entries may be:

* Invocation-scoped
* Working-session-scoped
* Conversation-scoped
* Task-scoped
* Workflow-scoped
* Project-scoped with limited retention

Memory expiry is governed by policy.

## 15.12 Failure Strategy

* Memory is recoverable context and must not corrupt authoritative state.
* Failed Memory writes are reported but do not silently fail.
* Task, Workflow, and Knowledge state remain authoritative.
* Summarization failures preserve original Memory when possible.
* Expiry failures are logged and retried.
* Deleted Memory must not be returned by normal retrieval.
* Partial retrieval must be identified.

## 15.13 Performance Considerations

* Active Memory size must be bounded.
* Large histories should be summarized.
* Retrieval should be scoped before ranking.
* Expired Memory should be removed or excluded efficiently.
* Memory writes should not block critical execution paths unnecessarily.
* Recent Memory may use fast local storage.

## 15.14 Security Considerations

* Sensitive Memory retention must be minimized.
* Memory must be isolated by user, project, session, Task, and Workflow.
* Deletion requests must be enforceable.
* Conversation and execution content must follow access controls.
* Memory summaries must not reintroduce redacted secrets.
* Promotion from Memory to Knowledge requires explicit governance.
* External AI providers must not receive Memory outside the approved disclosure policy.

## 15.15 Related Documents

* `0260-DataArchitecture.md`
* `0360-KnowledgeModel.md`
* `0290-SecurityArchitecture.md`
* `0240-StateModel.md`

---

# 16. Event Bus

## 16.1 Purpose

The Event Bus reduces coupling by providing event publication, routing, and subscription.

## 16.2 Responsibilities

* Register event subscriptions
* Publish events
* Route events
* Dispatch events
* Apply delivery policy
* Isolate consumer failures
* Track delivery status
* Apply bounded retry
* Support dead-letter handling when configured
* Expose event diagnostics
* Preserve event correlation identifiers

The Event Bus does not:

* Define domain meaning
* Own component state
* Replace synchronous request and response contracts
* Guarantee distributed transactions

## 16.3 Owns

* Subscription registry
* Event routing metadata
* Delivery state
* Retry state
* Dead-letter information
* Event correlation metadata

## 16.4 Inputs

* Domain events
* Integration events
* Subscription registrations
* Delivery policies
* Event filters
* Shutdown signals

## 16.5 Outputs

* Event deliveries
* Delivery acknowledgements
* Delivery failures
* Dead-letter records
* Event diagnostics
* Event Bus health status

## 16.6 Dependencies

* Logging
* Configuration
* Event serializer abstraction
* Optional transport adapters
* Clock abstraction
* Security policy

## 16.7 Used By

All components that publish or consume events.

## 16.8 Published Events

The Event Bus may publish infrastructure health events, but it does not define the domain meaning of transported events.

## 16.9 Consumed Events

The Event Bus receives all events submitted through its publication contract.

## 16.10 Extension Points

* In-process transport
* External message transport
* Event serializers
* Event filters
* Delivery policies
* Retry policies
* Dead-letter providers
* Observability adapters

## 16.11 Lifecycle

The Event Bus is application-scoped.

It initializes before event-producing components and stops after event producers have drained or stopped.

## 16.12 Failure Strategy

* Consumer failures are isolated.
* Retries are bounded.
* Poison events may be moved to a dead-letter store.
* One failed consumer does not block unrelated consumers.
* Delivery guarantees are explicit per transport.
* Event publication failure is reported to the publisher.
* Event loops must be detected or prevented by design.

## 16.13 Performance Considerations

* Queues must be bounded.
* Backpressure must be supported.
* Slow consumers must be observable.
* Delivery latency must be measurable.
* High-volume telemetry should not use the domain Event Bus unless explicitly designed for it.
* Event payloads should remain compact.

## 16.14 Security Considerations

* External event origins must be authenticated.
* Event payloads must be validated.
* Sensitive payloads must be protected.
* Subscription authorization must be enforced.
* Event logs must redact secrets.
* Replay and duplicate delivery must be considered.

## 16.15 Related Documents

* `0370-EventModel.md`
* `0230-InteractionModel.md`
* `0290-SecurityArchitecture.md`

---

# 17. Configuration

## 17.1 Purpose

Configuration provides validated, environment-aware runtime settings and secret abstraction.

## 17.2 Responsibilities

* Load Configuration sources
* Merge Configuration values
* Resolve environment-specific settings
* Validate required settings
* Produce typed Configuration
* Support secure secret references
* Record Configuration source metadata
* Support controlled reload where applicable
* Preserve the last valid Configuration snapshot

## 17.3 Owns

* Effective Configuration snapshot
* Configuration source metadata
* Configuration validation result
* Configuration version
* Reload status

## 17.4 Inputs

* Configuration files
* Environment variables
* Command-line arguments
* User settings
* Project settings
* Secret provider references
* Runtime reload commands

## 17.5 Outputs

* Typed Configuration values
* Validation errors
* Effective Configuration metadata
* Configuration change notifications
* Secret references

## 17.6 Dependencies

* Configuration source abstractions
* Secret provider abstractions
* Logging with redaction
* Validation abstractions
* Filesystem or environment adapters

## 17.7 Used By

* Agent09 Host
* All configurable components
* Tool Host
* AI provider adapters
* Storage adapters

## 17.8 Published Events

* `ConfigurationLoaded`
* `ConfigurationValidated`
* `ConfigurationValidationFailed`
* `ConfigurationChanged`
* `ConfigurationReloadFailed`

## 17.9 Consumed Events

* Runtime reload requests
* Environment changes where supported
* Secret rotation notifications

## 17.10 Extension Points

* Configuration sources
* Configuration validators
* Reload providers
* Secret providers
* Environment selectors
* Configuration migration providers

## 17.11 Lifecycle

Configuration initializes before dependent components.

Immutable Configuration snapshots are preferred during active execution.

Reload creates a new validated snapshot.

## 17.12 Failure Strategy

* Missing required Configuration causes startup failure.
* Invalid reloads do not replace the last valid snapshot.
* Secret resolution failures are explicit.
* Optional settings use documented defaults.
* Configuration source conflicts follow deterministic precedence.

## 17.13 Performance Considerations

* Parsed Configuration should be cached.
* Remote secret lookup should not occur in hot paths.
* Reload validation should be incremental where possible.
* Components should not repeatedly parse raw Configuration.

## 17.14 Security Considerations

* Secret values must never appear in logs or events.
* Secret references are preferred over direct values.
* Configuration files containing secrets require restrictive permissions.
* Configuration mutation requires authorization.
* Effective Configuration inspection must redact sensitive values.

## 17.15 Related Documents

* `0270-DeploymentArchitecture.md`
* `0290-SecurityArchitecture.md`
* `0030-VersioningPolicy.md`

---

# 18. Logging

## 18.1 Purpose

Logging provides observability for operation, diagnosis, auditing, and performance analysis.

## 18.2 Responsibilities

* Produce structured logs
* Produce traces
* Produce metrics
* Maintain correlation identifiers
* Record diagnostics
* Record security-relevant audit events
* Redact sensitive values
* Export telemetry
* Apply sampling
* Apply retention policy
* Expose telemetry pipeline health

## 18.3 Owns

* Logging pipeline configuration
* Correlation Context
* Telemetry buffering state
* Sink registrations
* Sampling state
* Redaction configuration
* Telemetry pipeline health

## 18.4 Inputs

* Structured logs
* Trace spans
* Metrics
* Audit records
* Diagnostic events
* Correlation metadata
* Configuration

## 18.5 Outputs

* Log records
* Trace records
* Metrics
* Audit records
* Diagnostic exports
* Pipeline health status

## 18.6 Dependencies

* Configuration
* Telemetry sink abstractions
* Exporter abstractions
* Redaction providers
* Clock abstraction

## 18.7 Used By

All components and operators.

## 18.8 Published Events

Logging may publish telemetry pipeline health events, but it must prevent telemetry event loops.

## 18.9 Consumed Events

Logging may consume selected domain and infrastructure events for audit or diagnostics.

## 18.10 Extension Points

* Log sinks
* Trace exporters
* Metric exporters
* Enrichers
* Samplers
* Redactors
* Audit sinks
* Retention providers

## 18.11 Lifecycle

Bootstrap Logging initializes before normal component composition.

The full Logging pipeline initializes after Configuration.

Logging is flushed and disposed after other components stop.

## 18.12 Failure Strategy

* Noncritical sink failure should not stop core execution.
* Critical audit failure must be reported.
* Bounded buffers prevent unbounded memory growth.
* Fallback sinks may preserve essential diagnostics.
* Telemetry failures must not recursively generate unlimited telemetry.

## 18.13 Performance Considerations

* Logging should be asynchronous where safe.
* Buffers must be bounded.
* High-volume events should use sampling.
* Structured fields should avoid unnecessary serialization cost.
* Traces should preserve Task, Workflow, Execution, and Tool correlation.

## 18.14 Security Considerations

* Secrets and personal data must be redacted.
* Audit records must preserve integrity.
* Telemetry access must be controlled.
* Retention periods must follow policy.
* Prompt and model response logging must be configurable and redacted.
* Tool command logs must not expose credentials.

## 18.15 Related Documents

* `0270-DeploymentArchitecture.md`
* `0290-SecurityArchitecture.md`
* Future Observability Specification

---

# 19. Tool Model

Tools are plugins managed exclusively by the Tool Host.

Initial Tool families include:

```text
Tool Host
├── Git Tool
├── Build Tool
├── Visual Studio Tool
├── PowerPoint Tool
├── Screenshot Tool
├── Image Compare Tool
├── MCP Tool
└── Future Tools
```

A Tool may provide one or more capabilities.

Examples:

* Repository inspection
* Git branch operations
* Build execution
* Test execution
* Visual Studio automation
* PowerPoint automation
* Screenshot capture
* Visual comparison
* MCP protocol access

Tools must follow these rules:

1. Tools are registered through the Tool Host.
2. Tools are invoked through the Tool Host.
3. Tools do not communicate directly with one another.
4. Tools do not schedule Workflows.
5. Tools do not mutate Tasks directly.
6. Tools do not select AI models.
7. Tools do not write authoritative Knowledge directly.
8. Tool failures are returned to the Execution Engine.
9. Tool capabilities are described independently of concrete Tool implementations.
10. Tool access is governed by authorization and execution policies.

---

# 20. Memory and Knowledge Boundary

Memory and Knowledge serve different architectural purposes.

| Concern          | Memory Manager                             | Knowledge Manager                    |
| ---------------- | ------------------------------------------ | ------------------------------------ |
| Primary purpose  | Preserve working context                   | Preserve durable engineering assets  |
| Typical lifetime | Short or medium term                       | Long term                            |
| Authority        | Contextual and provisional                 | Governed and traceable               |
| Examples         | Conversation, recent results, Task history | Architecture, ADRs, approved lessons |
| Automatic expiry | Common                                     | Policy-dependent                     |
| Human approval   | Not always required for storage            | Required for authoritative capture   |
| Used for context | Yes                                        | Yes                                  |
| Source of truth  | No                                         | May reference authoritative sources  |
| Promotion        | Can propose promotion                      | Accepts governed capture             |

Memory must not silently become Knowledge.

A promotion process must preserve:

* Original source
* Human or policy approval
* Provenance
* Version
* Capture rationale
* Related Task and Workflow references

---

# 21. Reasoning, Planning, Workflow, and Execution Boundary

The following boundaries are mandatory.

## 21.1 Reasoning Engine

Determines what the model concludes from the supplied context.

It does not create the final approved Execution Plan.

## 21.2 Planner

Transforms validated reasoning into a structured Execution Plan.

It does not execute Plan Steps.

## 21.3 Workflow Engine

Coordinates Plan Step ordering and state.

It does not invoke Tools directly.

## 21.4 Execution Engine

Executes one Workflow Step at a time under runtime policy.

It does not own Workflow state.

## 21.5 Tool Host

Resolves and invokes concrete Tools.

It does not coordinate the wider Workflow.

```text
Reasoning Result
    |
    v
Execution Plan
    |
    v
Workflow Coordination
    |
    v
Step Execution
    |
    v
Tool Invocation
```

---

# 22. Ownership Matrix

| Component         | Primary Ownership                                         |
| ----------------- | --------------------------------------------------------- |
| Agent09 Host      | Application lifecycle and composition                     |
| Task Manager      | Tasks                                                     |
| Context Manager   | Context Packages and token-budget decisions               |
| Reasoning Engine  | Model routing, invocation attempts, and Reasoning Results |
| Planner           | Execution Plans                                           |
| Workflow Engine   | Workflow instances and Workflow state                     |
| Execution Engine  | Execution Contexts and execution attempts                 |
| Tool Host         | Tool registry and capability catalog                      |
| Knowledge Manager | Durable engineering Knowledge                             |
| Memory Manager    | Working, session, conversation, and Task Memory           |
| Event Bus         | Event subscriptions, routing, and delivery state          |
| Configuration     | Effective Configuration snapshot                          |
| Logging           | Telemetry pipelines and correlation context               |

A component must not mutate state owned by another component.

State changes occur only through the owning component's public contract.

---

# 23. Dependency Rules

## 23.1 General Rules

1. Components depend on public contracts, not concrete implementations.
2. The Agent09 Host composes dependencies.
3. Components do not instantiate peer components directly.
4. Dependency Injection is used at composition boundaries.
5. Shared models crossing boundaries are immutable or treated as immutable.
6. Optional integrations are represented through abstractions.
7. Infrastructure concerns do not leak into Domain ownership.
8. Circular component dependencies are prohibited.

## 23.2 Execution Flow Dependencies

```text
Task Manager
    |
    v
Context Manager
    |
    v
Reasoning Engine
    |
    v
Planner
    |
    v
Workflow Engine
    |
    v
Execution Engine
    |
    v
Tool Host
    |
    v
Tool
```

This diagram represents the primary processing flow, not permission for uncontrolled direct state access.

## 23.3 Supporting Dependencies

```text
Context Manager
├── Knowledge Manager
└── Memory Manager

Reasoning Engine
├── Context Manager
├── Memory Manager
└── AI Provider Adapters

All Runtime Components
├── Event Bus
├── Configuration
└── Logging
```

## 23.4 Forbidden Dependencies

The following direct dependencies are prohibited:

```text
Tool -> Tool
Tool -> Workflow Engine
Tool -> Task Manager
Tool -> Knowledge Manager
Execution Engine -> Planner
Workflow Engine -> AI Provider
Planner -> Tool Implementation
Task Manager -> Tool Host
Memory Manager -> Task Internal State
Knowledge Manager -> Workflow Internal State
```

---

# 24. Communication Rules

## 24.1 Public Contracts

Components communicate only through public contracts.

Concrete implementation types are not shared across component boundaries.

## 24.2 Synchronous Communication

Synchronous calls are used when:

* An immediate result is required
* The operation is bounded
* The caller must decide the next action from the result
* Failure must be returned directly

Examples:

* Retrieve a Task
* Resolve a Tool capability
* Prepare a Context Package
* Validate an Execution Plan

## 24.3 Event Communication

Events are used when:

* Multiple components may observe a state change
* The publisher does not require an immediate response
* Work may continue asynchronously
* Coupling should remain low

Events do not transfer state ownership.

## 24.4 Command Communication

Commands request a state change from the owning component.

Examples:

* Cancel Task
* Start Workflow
* Execute Workflow Step
* Register Tool
* Store Memory
* Capture Knowledge

## 24.5 Correlation

All significant operations must support correlation across:

* User request
* Task
* Context preparation
* Reasoning operation
* Execution Plan
* Workflow
* Workflow Step
* Execution
* Tool invocation
* Memory entry
* Knowledge entry

---

# 25. Event Ownership

Each event is defined by the component that owns the state change represented by that event.

Examples:

| Event                  | Owner             |
| ---------------------- | ----------------- |
| `TaskCreated`          | Task Manager      |
| `ContextPrepared`      | Context Manager   |
| `ReasoningCompleted`   | Reasoning Engine  |
| `PlanCreated`          | Planner           |
| `WorkflowStarted`      | Workflow Engine   |
| `ExecutionCompleted`   | Execution Engine  |
| `ToolRegistered`       | Tool Host         |
| `MemoryStored`         | Memory Manager    |
| `KnowledgeCaptured`    | Knowledge Manager |
| `ConfigurationChanged` | Configuration     |

Consumers must not infer undocumented state from an event.

Event schemas and delivery semantics are defined in `0370-EventModel.md`.

---

# 26. Lifecycle

## 26.1 Startup Order

```text
Process Start
    |
    v
Bootstrap Logging
    |
    v
Load Configuration
    |
    v
Validate Configuration
    |
    v
Initialize Event Bus
    |
    v
Register Core Components
    |
    v
Initialize Persistence and Provider Adapters
    |
    v
Discover and Register Tools
    |
    v
Validate Runtime Health
    |
    v
Application Ready
```

## 26.2 Runtime

```text
Human Intent
    |
    v
Task Processing
    |
    v
Context Preparation
    |
    v
Reasoning
    |
    v
Planning
    |
    v
Workflow Coordination
    |
    v
Execution
    |
    v
Tool Invocation
    |
    v
Memory and Knowledge Processing
    |
    v
Human Review
```

## 26.3 Shutdown Order

```text
Stop New Intake
    |
    v
Signal Cancellation
    |
    v
Drain or Suspend Active Workflows
    |
    v
Persist Durable State
    |
    v
Dispose Tools
    |
    v
Stop Core Components
    |
    v
Stop Event Bus
    |
    v
Flush Logging
    |
    v
Process Stop
```

---

# 27. Failure Rules

## 27.1 General Rules

* Failures are explicit.
* Failures are structured.
* Failures are correlated.
* Failures preserve diagnostic context.
* Failures do not erase the last valid state.
* Failures are never silently converted into success.
* Retry is bounded.
* Cancellation is distinct from failure.
* Timeout is distinct from cancellation.
* Unknown failures are not misclassified as transient.

## 27.2 Failure Direction

Failure reports propagate upward:

```text
Tool
    |
    v
Tool Host
    |
    v
Execution Engine
    |
    v
Workflow Engine
    |
    v
Task Manager
    |
    v
Human Review
```

Recovery and cancellation commands propagate downward:

```text
Human or Policy
    |
    v
Task / Workflow Control
    |
    v
Execution Engine
    |
    v
Tool Host
    |
    v
Tool
```

## 27.3 Retry Ownership

The component owning the operation owns the retry decision.

Examples:

* Reasoning retry: Reasoning Engine
* Execution retry: Execution Engine
* Event delivery retry: Event Bus
* Knowledge indexing retry: Knowledge Manager
* Configuration reload retry: Configuration

## 27.4 Escalation Ownership

AI model escalation is owned exclusively by the Reasoning Engine.

A Tool failure does not directly invoke a Frontier model.

The failure is first returned through Execution and Workflow coordination.

---

# 28. Local and Frontier Provider Rules

## 28.1 Local Default

Local AI is the default for:

* Code generation
* Test generation
* Refactoring
* Repetitive implementation
* Local repository analysis
* Routine documentation support
* Build-failure diagnosis
* Workflow assistance

## 28.2 Frontier Escalation

Frontier AI may be used for:

* Repeated Local reasoning failure
* New architecture problems
* Problems outside Local model capability
* Security-sensitive reasoning
* High-impact design review
* Explicit human request
* Policy-defined validation

## 28.3 Escalation Record

Each escalation must record:

* Task identifier
* Reasoning operation identifier
* Local provider
* Number of Local attempts
* Failure reasons
* Escalation policy
* Approval status
* Frontier provider
* Disclosed Context
* Frontier result
* Final outcome

## 28.4 Implementation Responsibility

When a Frontier model provides a solution, Local tools and models may perform implementation, testing, and iteration.

Frontier output does not bypass Planner, Workflow, Execution, Tool, or approval boundaries.

---

# 29. Performance Principles

* All external operations must support timeout.
* Long-running operations must support cancellation.
* Concurrency must be bounded.
* Queues must support backpressure.
* Context size must be budgeted.
* Local model execution must respect GPU and memory constraints.
* Tool output must support streaming or bounded buffering.
* Durable state changes should be incremental.
* Frequently used metadata may be cached.
* Cache entries must preserve version and provenance.
* Performance optimization must not weaken correctness or security.

---

# 30. Security Principles

* Human authority is preserved.
* Least privilege applies to every Tool and provider.
* Secrets are represented through secure references.
* Model output is treated as untrusted input.
* Retrieved documents are treated as potentially hostile input.
* Prompt injection does not override system or project policy.
* Destructive operations require approval where policy defines.
* Frontier disclosure is explicit and auditable.
* Memory and Knowledge respect access boundaries.
* Logs and events redact sensitive values.
* External adapters operate within defined trust boundaries.
* Authorization is checked by the component owning the protected operation.

---

# 31. Architectural Constraints

1. Each component has one primary responsibility.
2. Each component exposes public contracts.
3. Components remain independently testable.
4. Dependency Injection is used at composition boundaries.
5. Core architecture remains independent of specific AI providers.
6. Core architecture remains independent of specific Tools.
7. Core architecture remains independent of Visual Studio, PowerPoint, Git, or MCP implementations.
8. Tools do not communicate directly.
9. The Planner does not execute.
10. The Workflow Engine coordinates.
11. The Execution Engine executes.
12. The Tool Host manages Tools.
13. The Reasoning Engine is the only AI provider boundary.
14. Memory is not Knowledge.
15. Model output is not automatically authoritative.
16. Human authority remains final.
17. Documentation is authoritative.
18. Code implements approved documentation.

---

# 32. Traceability

## 32.1 Derived From

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`

## 32.2 Referenced By

* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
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

# 33. References

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
