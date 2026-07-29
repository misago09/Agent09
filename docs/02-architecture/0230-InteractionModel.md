# 0230-InteractionModel.md

---

# Document Metadata

| Field        | Value                                                                                                                                     |
| ------------ | ----------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Interaction Model                                                                                                                         |
| Document ID  | ARC-0230                                                                                                                                  |
| Version      | 1.0.0                                                                                                                                     |
| Status       | Draft                                                                                                                                     |
| Owner        | Agent09 Architecture Team                                                                                                                 |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md` |
| Last Updated | 2026-07-29                                                                                                                                |

---

# 1. Purpose

This document defines how Agent09 components interact to perform AI-assisted engineering work.

It describes:

* End-to-end interaction flow
* Command, Query, Result, and Event communication
* Component collaboration boundaries
* Human approval interactions
* Context preparation
* Local AI reasoning
* Frontier AI escalation
* Planning
* Workflow coordination
* Step execution
* Tool invocation
* Failure propagation
* Retry and recovery
* Cancellation
* Memory capture
* Knowledge capture
* Human review

This document complements `0220-ComponentModel.md`.

The Component Model defines what each component owns.

The Interaction Model defines how those components collaborate without violating ownership boundaries.

---

# 2. Scope

This document defines interaction behavior for:

* Human request processing
* Task creation
* Context preparation
* AI provider routing
* Reasoning validation
* Execution Plan creation
* Plan approval
* Workflow creation
* Workflow Step scheduling
* Tool capability resolution
* Tool invocation
* Build and test execution
* Retry handling
* Local-to-Frontier escalation
* PowerPoint automation
* Screenshot capture
* Image comparison
* Git operations
* Memory storage
* Knowledge capture
* Human completion review

This document does not define:

* Concrete class implementations
* API signatures
* Serialization formats
* Database schemas
* Exact state enumerations
* Tool-specific command syntax
* Provider-specific prompt formats
* User interface design
* Deployment topology

Exact state transitions are defined in `0240-StateModel.md`.

---

# 3. Interaction Principles

## 3.1 Human Authority Is Final

The Human defines intent, reviews significant decisions, authorizes privileged actions, and accepts or rejects final outcomes.

Agent09 must not infer Human approval from silence.

AI output does not replace Human authority.

## 3.2 State Changes Occur Through Owners

A component may request a state change, but only the owning component performs that change.

Examples:

* Only the Task Manager changes Task state.
* Only the Workflow Engine changes Workflow state.
* Only the Execution Engine changes Execution state.
* Only the Tool Host changes Tool registration and Tool health state.
* Only the Memory Manager stores or deletes Memory.
* Only the Knowledge Manager accepts or rejects Knowledge capture.

## 3.3 Components Use Public Contracts

Components communicate through public contracts.

A component must not:

* Read another component's internal state directly
* Mutate another component's owned state
* Instantiate another component's implementation directly
* Bypass an approval or security boundary
* Call a Tool implementation directly

## 3.4 Commands Request Action

A Command asks an owning component to perform an operation.

Examples:

* `CreateTask`
* `PrepareContext`
* `StartReasoning`
* `CreatePlan`
* `ApprovePlan`
* `StartWorkflow`
* `ExecuteStep`
* `InvokeTool`
* `StoreMemory`
* `CaptureKnowledge`

A Command may be:

* Accepted
* Rejected
* Completed
* Failed
* Cancelled
* Timed out

## 3.5 Queries Retrieve Information

A Query retrieves information without changing owned state.

Examples:

* Retrieve Task
* Retrieve Workflow status
* Retrieve Tool capabilities
* Retrieve Memory
* Retrieve Knowledge
* Inspect provider health

A Query must not silently perform a state-changing operation.

## 3.6 Results Complete Direct Requests

A Result communicates the outcome of a direct operation.

A Result must distinguish:

* Success
* Partial success
* Failure
* Cancellation
* Timeout
* Rejection
* Unavailability

## 3.7 Events Announce Facts

An Event communicates that something has happened.

Examples:

* `TaskCreated`
* `ContextPrepared`
* `ReasoningCompleted`
* `PlanCreated`
* `WorkflowStarted`
* `ExecutionCompleted`
* `ToolInvocationFailed`
* `MemoryStored`
* `KnowledgeCaptured`

Events do not request work.

Events do not transfer ownership.

## 3.8 Local First

The Reasoning Engine uses a Local AI provider by default.

Frontier AI is used only through an explicit escalation policy.

## 3.9 Planning and Execution Are Separate

The Planner defines what should be executed.

The Workflow Engine coordinates execution order.

The Execution Engine executes Workflow Steps.

The Tool Host resolves and invokes concrete Tool capabilities.

## 3.10 Tools Do Not Communicate Directly

A Tool must not invoke another Tool directly.

Interactions involving multiple Tools must be coordinated through a Workflow.

## 3.11 Failures Propagate Upward

Failures propagate from the failing operation toward the component responsible for coordination and Human reporting.

```text
External System
    |
    v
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

## 3.12 Recovery Commands Propagate Downward

Retry, recovery, cancellation, approval, and redirection commands propagate through the owning components.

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

## 3.13 Memory Is Not Knowledge

Execution context may be stored automatically as Memory according to policy.

Durable Knowledge requires governed capture, validation, and traceability.

---

# 4. Interaction Participants

| Participant       | Primary Interaction Role                                  |
| ----------------- | --------------------------------------------------------- |
| Human             | Defines intent, approves, redirects, reviews, and cancels |
| Agent09 Host      | Composes the application and controls runtime lifecycle   |
| Task Manager      | Creates and governs Tasks                                 |
| Context Manager   | Produces bounded and traceable Context Packages           |
| Reasoning Engine  | Routes, invokes, and validates AI reasoning               |
| Planner           | Produces Execution Plans                                  |
| Workflow Engine   | Coordinates plan execution                                |
| Execution Engine  | Executes Workflow Steps                                   |
| Tool Host         | Resolves and invokes Tools                                |
| Tool              | Performs a concrete external operation                    |
| External System   | Provides an external engineering capability               |
| Memory Manager    | Preserves working and execution context                   |
| Knowledge Manager | Preserves governed engineering Knowledge                  |
| Event Bus         | Delivers events                                           |
| Configuration     | Supplies validated runtime policy and settings            |
| Logging           | Records logs, traces, metrics, and audit information      |

---

# 5. Interaction Types

## 5.1 Command

A Command requests a state-changing operation.

```text
Sender
    |
    | Command
    v
Owning Component
    |
    | Result
    v
Sender
```

A Command must include sufficient correlation information.

## 5.2 Query

A Query requests information.

```text
Requester
    |
    | Query
    v
Information Owner
    |
    | Query Result
    v
Requester
```

Queries are read-only from the caller's perspective.

## 5.3 Event

An Event announces a completed fact.

```text
Publisher
    |
    | Event
    v
Event Bus
    |
    +--> Subscriber A
    +--> Subscriber B
    +--> Subscriber C
```

The publisher does not assume that all subscribers complete successfully.

## 5.4 Approval Request

An Approval Request pauses or blocks an operation until a Human or policy authority responds.

```text
Agent09
    |
    | Approval Request
    v
Human
    |
    +--> Approve
    +--> Reject
    +--> Modify
    +--> Cancel
```

## 5.5 Progress Notification

Long-running operations report progress without changing the final outcome.

Progress may include:

* Current phase
* Completed items
* Total items
* Current Tool
* Current attempt
* Elapsed duration
* Estimated remaining work when reliable
* Waiting reason
* Approval requirement

---

# 6. Correlation and Causation

Every significant operation must be traceable.

## 6.1 Correlation Identifiers

Agent09 should support the following identifiers:

* User Request ID
* Task ID
* Context Request ID
* Context Package ID
* Reasoning Operation ID
* Model Invocation ID
* Escalation ID
* Execution Plan ID
* Workflow ID
* Workflow Step ID
* Execution ID
* Execution Attempt ID
* Tool Invocation ID
* Memory Entry ID
* Knowledge Entry ID
* Approval ID
* Audit Record ID

## 6.2 Causation

Each operation should identify the operation that caused it.

Example:

```text
User Request
    causes Task
        causes Context Request
            causes Reasoning Operation
                causes Execution Plan
                    causes Workflow
                        causes Execution
                            causes Tool Invocation
```

## 6.3 Correlation Rules

* Child operations inherit the Task correlation.
* Retries retain the same operation identity and use a new attempt identity.
* Replanning creates a new Execution Plan version.
* Recovery creates a new recovery attempt.
* Frontier escalation remains correlated to the original Local reasoning problem.
* Memory and Knowledge entries preserve source references.

---

# 7. Primary End-to-End Interaction

```text
Human
    |
    | Engineering Intent
    v
Task Manager
    |
    | Task
    v
Context Manager
    |
    | Context Package
    v
Reasoning Engine
    |
    | Validated Reasoning Result
    v
Planner
    |
    | Execution Plan
    v
Human Approval or Policy Approval
    |
    v
Workflow Engine
    |
    | Workflow Step Dispatch
    v
Execution Engine
    |
    | Tool Invocation Request
    v
Tool Host
    |
    | Tool Invocation
    v
Tool
    |
    | External Operation
    v
External System
    |
    | Result
    v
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
    +--> Task Manager
    +--> Memory Manager
    +--> Knowledge Manager
    |
    v
Human Review
```

Not every Task requires every component.

A read-only query may complete without a Workflow.

A privileged change generally requires the full flow.

---

# 8. Task Creation Interaction

## 8.1 Purpose

Convert Human intent into a governed Task.

## 8.2 Sequence

```text
Human
    |
    | CreateTask
    v
Task Manager
    |
    | Validate intent and metadata
    |
    | Persist Task
    |
    | Publish TaskCreated
    v
Event Bus
    |
    +--> Memory Manager
    +--> Context Manager
    +--> Human Interface
```

## 8.3 Inputs

* Human request
* Project reference
* Priority
* Constraints
* Attachments
* Parent Task reference
* Requested deadline where applicable

## 8.4 Outputs

* Task ID
* Initial Task state
* Validation result
* Missing-information report
* Correlation metadata

## 8.5 Failure Conditions

* Invalid project reference
* Unauthorized Task creation
* Invalid parent relationship
* Missing required intent
* Persistence failure

## 8.6 Interaction Rules

* The original Human request is preserved.
* The Task Manager does not infer an Execution Plan.
* Missing information may be represented as a Task blocker.
* Task creation does not automatically authorize execution.

---

# 9. Context Preparation Interaction

## 9.1 Purpose

Produce a bounded, relevant, secure, and traceable Context Package.

## 9.2 Sequence

```text
Task Manager
    |
    | PrepareContext
    v
Context Manager
    |
    +--> Query Task
    +--> Query Knowledge
    +--> Query Memory
    +--> Query Repository
    +--> Query Documentation
    |
    | Rank and filter sources
    | Apply access policy
    | Apply token budget
    | Compress if required
    |
    | Context Package
    v
Reasoning Engine
```

## 9.3 Context Sources

* Task objective
* Task constraints
* Human attachments
* Repository files
* Git status and history
* Architecture documents
* Domain documents
* Specifications
* ADRs
* Knowledge entries
* Memory entries
* Recent Workflow results
* Relevant Tool output

## 9.4 Outputs

The Context Package includes:

* Selected context items
* Source provenance
* Relevance metadata
* Security classification
* Token estimate
* Omitted sources
* Truncation report
* Compression report
* Context version

## 9.5 Failure Conditions

* Required source unavailable
* Unauthorized source
* Context exceeds policy limits
* Token estimate unavailable
* Compression failure
* Repository access failure
* Malformed source content

## 9.6 Interaction Rules

* Optional source failure may produce partial context.
* Required source failure blocks reasoning.
* Prompt injection content does not override system policy.
* Source provenance is retained after summarization.
* Frontier disclosure policy is not applied until escalation is evaluated.

---

# 10. Local AI Reasoning Interaction

## 10.1 Purpose

Use a Local AI provider to produce a validated reasoning result.

## 10.2 Sequence

```text
Context Manager
    |
    | Context Package
    v
Reasoning Engine
    |
    | Select Local Provider
    | Build Prompt
    | Validate limits
    |
    v
Local AI Provider
    |
    | Model Output
    v
Reasoning Engine
    |
    | Parse
    | Validate
    | Normalize
    |
    +--> Success
    +--> Retry
    +--> Escalation Evaluation
    +--> Failure
```

## 10.3 Provider Selection Inputs

* Required reasoning capability
* Model context limit
* Local provider health
* GPU and memory availability
* Latency budget
* Task sensitivity
* Project policy
* Previous attempt history

## 10.4 Validation

The Reasoning Engine validates:

* Output structure
* Required fields
* Internal consistency
* Referenced source availability
* Policy compliance
* Tool capability references
* Uncertainty markers
* Unsupported assumptions
* Malformed commands

## 10.5 Retry Conditions

A Local reasoning retry may occur when:

* Output structure is invalid
* Required fields are missing
* The response is incomplete
* The provider fails transiently
* The prompt exceeds provider constraints and can be safely reduced
* The response fails a deterministic validator
* A revised prompt can reasonably correct the failure

## 10.6 Retry Rules

* Retry is bounded.
* Each retry records its reason.
* An unchanged prompt must not be repeated indefinitely.
* Previous failures may be included in the revised prompt.
* Retry does not reset Task correlation.
* Retry attempts receive unique attempt identifiers.

---

# 11. Frontier Escalation Interaction

## 11.1 Purpose

Use a Frontier AI provider when Local reasoning is insufficient or policy requires escalation.

## 11.2 Escalation Triggers

Escalation may be considered when:

* The same problem fails repeatedly with Local AI.
* The required capability is unavailable locally.
* The problem involves a new architecture decision.
* The problem falls outside the Local provider's validated capability.
* A security-sensitive decision requires Frontier review.
* The Human explicitly requests Frontier reasoning.
* Project policy requires external validation.
* Local context limits cannot safely support the task.

## 11.3 Sequence

```text
Reasoning Engine
    |
    | Local failure history
    v
Evaluate Escalation Policy
    |
    +--> Escalation Not Allowed
    |       |
    |       v
    |   Return Failure
    |
    +--> Human Approval Required
    |       |
    |       v
    |   Human
    |       |
    |       +--> Approve
    |       +--> Reject
    |
    +--> Escalation Approved
            |
            v
    Prepare Disclosure-Safe Context
            |
            v
    Frontier AI Provider
            |
            v
    Validate Frontier Result
            |
            +--> Success
            +--> Failure
```

## 11.4 Disclosure Preparation

Before sending context externally, Agent09 must:

* Identify sensitive content
* Remove secrets
* Exclude unauthorized files
* Limit context to what is necessary
* Record disclosed sources
* Record provider identity
* Record Human approval when required

## 11.5 Escalation Record

The escalation record includes:

* Task ID
* Reasoning Operation ID
* Local provider
* Local attempt count
* Failure reasons
* Escalation policy
* Approval decision
* Frontier provider
* Disclosed context
* Frontier usage metadata
* Validation result
* Final disposition

## 11.6 Failure Conditions

* Escalation not authorized
* Frontier provider unavailable
* Disclosure policy rejection
* Context cannot be safely reduced
* Frontier response invalid
* Cost or rate limit exceeded
* Human rejection
* Timeout

## 11.7 Interaction Rules

* Frontier AI does not execute Tools.
* Frontier output does not bypass the Planner.
* Frontier output is validated like Local output.
* Frontier failure is explicit.
* Local implementation may continue after Frontier reasoning succeeds.

---

# 12. Planning Interaction

## 12.1 Purpose

Transform a Task and validated reasoning into an Execution Plan.

## 12.2 Sequence

```text
Reasoning Engine
    |
    | Reasoning Result
    v
Planner
    |
    +--> Query Task
    +--> Query Context
    +--> Query Tool Capabilities
    +--> Query Policies
    |
    | Decompose work
    | Order steps
    | Define acceptance criteria
    | Identify approvals
    | Validate plan
    |
    v
Execution Plan
```

## 12.3 Execution Plan Contents

An Execution Plan includes:

* Plan ID
* Plan version
* Task reference
* Objective
* Assumptions
* Risks
* Plan Steps
* Step dependencies
* Required Tool capabilities
* Input and output expectations
* Acceptance criteria
* Retry eligibility
* Approval requirements
* Rollback or recovery information
* Completion criteria

## 12.4 Validation

The Planner validates:

* No cyclic dependencies
* Required capabilities exist
* Required inputs are available
* Acceptance criteria are measurable
* Privileged actions are marked
* Destructive actions are marked
* Approval requirements are present
* Steps do not bypass component boundaries
* Plan scope matches the Task

## 12.5 Failure Conditions

* Missing required context
* Unavailable Tool capability
* Invalid reasoning result
* Cyclic plan
* Unbounded plan
* Undefined acceptance criteria
* Unauthorized action
* Unresolvable dependency

## 12.6 Replanning

Replanning may occur when:

* A Tool becomes unavailable
* A Workflow Step fails permanently
* New Human constraints are provided
* An assumption is disproved
* Validation fails
* External state changes
* Frontier reasoning changes the solution

Replanning creates a new plan version.

The previous plan remains traceable.

---

# 13. Human Approval Interaction

## 13.1 Purpose

Obtain explicit Human authorization for actions that require review or elevated authority.

## 13.2 Approval Triggers

Approval may be required before:

* Direct changes to `main` or another protected branch
* File deletion
* Destructive Git operations
* Force push
* External publication
* Frontier AI disclosure
* Credential-sensitive operations
* PowerPoint file overwrite
* Screenshot capture of sensitive content
* Security-sensitive decisions
* Knowledge capture
* High-risk architecture changes

## 13.3 Sequence

```text
Planner or Workflow Engine
    |
    | Approval Request
    v
Human
    |
    +--> Approve
    +--> Reject
    +--> Modify
    +--> Cancel
```

## 13.4 Approval Request Contents

* Approval ID
* Task ID
* Plan ID
* Requested action
* Reason
* Risk
* Affected systems
* Affected files
* Expected result
* Rollback information
* Data disclosure summary
* Expiration time where applicable

## 13.5 Interaction Rules

* Approval applies only to the described scope.
* Material plan changes invalidate prior approval.
* Approval must be auditable.
* Rejection does not count as system failure.
* Human modification returns the plan for revision.
* Agent09 must not infer approval from previous similar actions.

---

# 14. Workflow Creation and Start Interaction

## 14.1 Purpose

Create a persistent Workflow from an approved Execution Plan.

## 14.2 Sequence

```text
Planner
    |
    | Approved Execution Plan
    v
Workflow Engine
    |
    | Validate approval
    | Create Workflow
    | Persist initial state
    | Publish WorkflowCreated
    |
    | StartWorkflow
    v
Workflow Running
```

## 14.3 Workflow Creation Inputs

* Approved Execution Plan
* Task reference
* Human approval records
* Workflow policy
* Scheduling constraints
* Cancellation policy
* Recovery policy

## 14.4 Outputs

* Workflow ID
* Initial Workflow state
* Workflow Step instances
* Progress model
* Correlation metadata

## 14.5 Failure Conditions

* Plan not approved
* Plan superseded
* Missing required approval
* Invalid Workflow definition
* Persistence failure
* Task cancelled
* Required capability unavailable

---

# 15. Workflow Step Scheduling Interaction

## 15.1 Purpose

Select eligible Workflow Steps for execution.

## 15.2 Sequence

```text
Workflow Engine
    |
    | Evaluate Workflow state
    | Evaluate dependencies
    | Evaluate conditions
    | Evaluate concurrency policy
    |
    +--> Step Ready
    +--> Step Waiting
    +--> Approval Required
    +--> Workflow Complete
    +--> Workflow Blocked
```

## 15.3 Eligibility Conditions

A Step is eligible when:

* Predecessor Steps are complete
* Required conditions are true
* Required approval is valid
* Required inputs exist
* Required Tool capability is available
* The Workflow is not paused or cancelled
* Concurrency limits permit execution

## 15.4 Parallel Execution

Parallel execution is allowed only when:

* Plan dependencies allow it
* Shared resources are safe
* Tool capabilities support concurrency
* Policy allows concurrent execution
* Results can be correlated independently

## 15.5 Interaction Rules

* The Workflow Engine does not invoke Tools.
* A Step dispatch creates an execution request.
* Duplicate dispatch must be prevented or handled idempotently.
* Workflow state is persisted around externally visible transitions.

---

# 16. Execution Interaction

## 16.1 Purpose

Execute one Workflow Step under runtime policy.

## 16.2 Sequence

```text
Workflow Engine
    |
    | ExecuteStep
    v
Execution Engine
    |
    | Create Execution Context
    | Apply timeout
    | Apply cancellation
    | Resolve Tool capability
    |
    v
Tool Host
    |
    | Invoke Tool
    v
Tool
```

## 16.3 Execution Context

The Execution Context includes:

* Execution ID
* Workflow ID
* Workflow Step ID
* Task ID
* Attempt number
* Tool capability
* Inputs
* Timeout
* Cancellation token
* Security context
* Retry policy
* Resource policy
* Correlation metadata

## 16.4 Execution Outputs

* Progress
* Tool result
* Normalized Step result
* Attempt history
* Timing information
* Resource usage
* Failure classification
* Retry decision

## 16.5 Failure Classification

Execution failures include:

* Transient
* Permanent
* Cancelled
* Timed out
* Policy rejected
* Unauthorized
* Tool unavailable
* External system unavailable
* Invalid input
* Invalid output
* Unknown

---

# 17. Tool Resolution Interaction

## 17.1 Purpose

Resolve a required capability to an available Tool.

## 17.2 Sequence

```text
Execution Engine
    |
    | ResolveCapability
    v
Tool Host
    |
    | Query capability catalog
    | Evaluate Tool health
    | Evaluate permission
    | Evaluate lifecycle
    |
    +--> Tool Selected
    +--> Multiple Candidates
    +--> Tool Unavailable
    +--> Permission Rejected
```

## 17.3 Selection Criteria

* Required capability
* Tool availability
* Tool health
* Platform compatibility
* Permission requirements
* Project policy
* Tool version
* Performance characteristics
* Security classification
* Execution environment

## 17.4 Interaction Rules

* The Planner selects capabilities, not concrete implementations.
* The Tool Host selects the concrete Tool.
* Tool selection must be traceable.
* An unavailable Tool may trigger Workflow recovery or replanning.
* Tool-specific details do not leak into core Domain concepts.

---

# 18. Tool Invocation Interaction

## 18.1 Purpose

Perform a concrete external operation through a Tool.

## 18.2 Sequence

```text
Tool Host
    |
    | Tool Invocation Request
    v
Tool
    |
    | Validate input
    | Acquire resources
    | Call External System
    |
    v
External System
    |
    | External Result
    v
Tool
    |
    | Normalize result
    | Release resources
    v
Tool Host
```

## 18.3 Tool Invocation Request

The request includes:

* Tool Invocation ID
* Capability
* Input payload
* Timeout
* Cancellation token
* Security context
* Project scope
* Working directory
* Output policy
* Correlation identifiers

## 18.4 Tool Invocation Result

The result includes:

* Success status
* Structured output
* Standard output where applicable
* Standard error where applicable
* Exit code where applicable
* Generated artifacts
* Timing information
* Diagnostic metadata
* Failure classification

## 18.5 Interaction Rules

* Tool input is validated.
* Tool output is treated as untrusted.
* Secrets are not returned in normal diagnostics.
* Large output uses streaming or bounded buffering.
* Tool lifecycle is managed by the Tool Host.
* Tool failure does not directly change Workflow state.

---

# 19. Build Success Interaction

## 19.1 Purpose

Build and validate a project successfully.

## 19.2 Sequence

```text
Workflow Engine
    |
    | Build Step
    v
Execution Engine
    |
    v
Tool Host
    |
    v
Build Tool
    |
    | Execute build command
    v
Build System
    |
    | Exit code 0
    | Build output
    | Artifacts
    v
Build Tool
    |
    v
Execution Engine
    |
    | Normalize Build Result
    v
Workflow Engine
    |
    | Mark Step Complete
    | Continue Workflow
```

## 19.3 Success Criteria

Build success requires:

* Process completed
* Exit code indicates success
* Required artifacts exist
* Required diagnostics contain no blocking error
* Timeout did not occur
* Cancellation did not occur

Text containing the word `success` is not sufficient by itself.

## 19.4 Result Handling

* Build result is stored in execution history.
* Relevant output may be stored in Memory.
* Generated artifacts are linked to the Workflow Step.
* The next eligible Step is scheduled.

---

# 20. Build Failure and Retry Interaction

## 20.1 Purpose

Diagnose and recover from a failed build.

## 20.2 Sequence

```text
Build Tool
    |
    | Build Failure
    v
Execution Engine
    |
    | Classify Failure
    v
Workflow Engine
    |
    +--> Retry Same Step
    +--> Request Diagnosis
    +--> Replan
    +--> Human Review
    +--> Fail Workflow
```

A diagnosis path may continue:

```text
Workflow Engine
    |
    | Diagnosis Request
    v
Context Manager
    |
    | Build logs
    | Changed files
    | Relevant source
    | Prior attempts
    v
Reasoning Engine
    |
    | Local diagnosis
    v
Planner
    |
    | Repair Plan
    v
Workflow Engine
    |
    | Execute Repair
    | Rebuild
```

## 20.3 Retry Eligibility

Retry without modification may be allowed for:

* Transient process failure
* Temporary file lock
* Temporary network dependency failure
* Build service unavailability
* Known safe initialization race

Retry without modification is not appropriate for:

* Compiler errors
* Test assertion failures
* Missing source code
* Invalid project configuration
* Deterministic dependency conflict

## 20.4 Repair Loop

```text
Build
    |
    +--> Success
    |
    +--> Failure
            |
            v
        Diagnose
            |
            v
        Plan Repair
            |
            v
        Apply Repair
            |
            v
        Build Again
```

## 20.5 Loop Boundaries

* Retry count is bounded.
* Repair attempt count is bounded.
* Each attempt records changed inputs.
* Repeated identical failure may trigger Frontier escalation.
* Human review is required when policy limits are reached.

---

# 21. Local Failure and Frontier Escalation Scenario

## 21.1 Purpose

Escalate a difficult engineering problem after repeated Local reasoning failure.

## 21.2 Sequence

```text
Reasoning Engine
    |
    | Local Attempt 1
    | Validation Failure
    |
    | Local Attempt 2
    | Validation Failure
    |
    | Local Attempt 3
    | Validation Failure
    v
Escalation Policy
    |
    +--> Escalation Denied
    |       |
    |       v
    |   Return Failure
    |
    +--> Human Approval Required
            |
            v
          Human
            |
            +--> Reject
            |
            +--> Approve
                    |
                    v
          Disclosure-Safe Context
                    |
                    v
          Frontier AI Provider
                    |
                    v
          Validated Frontier Result
                    |
                    v
                 Planner
                    |
                    v
          Local Implementation Workflow
```

## 21.3 Interaction Rules

* Local retry history is preserved.
* Frontier escalation uses the same Task.
* Disclosure-safe context may differ from Local context.
* Frontier output is not executed directly.
* Local models or Tools may implement the validated solution.
* The escalation result may become an ADR candidate.
* Human review remains final.

---

# 22. Code Generation Scenario

## 22.1 Purpose

Generate, validate, and commit code for an approved engineering Task.

## 22.2 Sequence

```text
Human
    |
    | Code Generation Request
    v
Task Manager
    |
    v
Context Manager
    |
    | Source files
    | Architecture
    | Specifications
    | Tests
    v
Reasoning Engine
    |
    | Local code reasoning
    v
Planner
    |
    | File changes
    | Tests
    | Build
    | Review
    | Git operations
    v
Human Approval
    |
    v
Workflow Engine
    |
    +--> Modify Files
    +--> Run Tests
    +--> Build
    +--> Review Diff
    +--> Commit
    v
Human Review
```

## 22.3 Required Boundaries

* Code generation follows approved architecture.
* The Reasoning Engine does not write files.
* File writes occur through an approved Tool.
* Public API changes require relevant documentation.
* Tests are executed before completion where applicable.
* Git commit occurs only after execution validation.
* Push to a protected branch requires applicable approval.

## 22.4 Failure Paths

* Generated code invalid
* Test failure
* Build failure
* Architecture violation
* Unauthorized file path
* Merge conflict
* Git authentication failure
* Protected branch rejection

---

# 23. PowerPoint Automated Test Scenario

## 23.1 Purpose

Open, operate, capture, and validate a PowerPoint presentation.

## 23.2 Sequence

```text
Human
    |
    | PowerPoint Test Request
    v
Task Manager
    |
    v
Context Manager
    |
    | Presentation path
    | Test criteria
    | Baseline images
    v
Planner
    |
    | Open presentation
    | Navigate slide
    | Start slideshow
    | Capture screenshot
    | Compare image
    | Close presentation
    v
Workflow Engine
    |
    v
Execution Engine
    |
    +--> PowerPoint Tool
    +--> Screenshot Tool
    +--> Image Compare Tool
    v
Human Review
```

## 23.3 Detailed Flow

```text
Workflow Engine
    |
    | Open Presentation Step
    v
PowerPoint Tool
    |
    | Presentation Opened
    v
Workflow Engine
    |
    | Navigate Slide Step
    v
PowerPoint Tool
    |
    | Slide Ready
    v
Workflow Engine
    |
    | Capture Screenshot Step
    v
Screenshot Tool
    |
    | Captured Image
    v
Workflow Engine
    |
    | Compare Image Step
    v
Image Compare Tool
    |
    | Comparison Result
    v
Workflow Engine
```

## 23.4 Result Categories

* Match
* Match within threshold
* Visual mismatch
* Screenshot failure
* Presentation automation failure
* Baseline unavailable
* Comparison engine failure
* Timeout
* Human review required

## 23.5 Interaction Rules

* PowerPoint, Screenshot, and Image Compare Tools do not call one another.
* The Workflow coordinates the sequence.
* Each Tool receives only the input it requires.
* Screenshots preserve Task and Workflow correlation.
* Visual mismatch is different from Tool failure.
* Baseline updates require approval according to policy.

---

# 24. Screenshot and Image Compare Scenario

## 24.1 Purpose

Capture visual output and compare it with an approved baseline.

## 24.2 Sequence

```text
Workflow Engine
    |
    | Capture Step
    v
Execution Engine
    |
    v
Screenshot Tool
    |
    | Actual Image
    v
Workflow Engine
    |
    | Compare Step
    v
Execution Engine
    |
    v
Image Compare Tool
    |
    | Actual Image
    | Baseline Image
    | Threshold
    v
Comparison Result
```

## 24.3 Comparison Result

The result includes:

* Match status
* Difference score
* Threshold
* Difference image
* Changed regions
* Image dimensions
* Comparison configuration
* Failure reason where applicable

## 24.4 Interaction Rules

* Capture failure is not a visual mismatch.
* Comparison failure is not a visual mismatch.
* Thresholds are explicit.
* Baselines are versioned.
* Sensitive screenshot content follows retention and access policy.
* Difference artifacts are linked to the originating execution.

---

# 25. Git Commit Scenario

## 25.1 Purpose

Create a traceable Git commit after successful validation.

## 25.2 Sequence

```text
Workflow Engine
    |
    | Inspect Repository Step
    v
Git Tool
    |
    | Status and Diff
    v
Workflow Engine
    |
    | Validate Changed Files
    | Confirm Tests and Build
    | Check Approval
    |
    | Commit Step
    v
Git Tool
    |
    | Create Commit
    v
Git Repository
    |
    | Commit Result
    v
Workflow Engine
```

## 25.3 Preconditions

* Target repository is valid.
* Changed files are expected.
* Required tests passed.
* Required build passed.
* Commit message is defined.
* Author identity is configured.
* Protected branch policy is respected.
* Required Human approval exists.

## 25.4 Commit Result

* Commit hash
* Commit message
* Branch
* Changed files
* Author
* Timestamp
* Git output
* Failure reason

## 25.5 Failure Conditions

* Repository unavailable
* No staged changes
* Author identity missing
* Hook failure
* Merge conflict
* Permission failure
* Protected branch restriction
* Invalid commit message
* Files changed after validation

## 25.6 Interaction Rules

* Agent09 must not report commit success without a confirmed commit hash.
* A local commit is different from a remote push.
* Push success requires remote confirmation.
* Git credentials remain outside the Task and model context.
* Force operations require explicit approval.

---

# 26. Git Push Scenario

## 26.1 Purpose

Push validated commits to an authorized remote branch.

## 26.2 Sequence

```text
Workflow Engine
    |
    | Push Approval Check
    v
Human or Policy
    |
    | Approved
    v
Execution Engine
    |
    v
Git Tool
    |
    | Push
    v
Remote Repository
    |
    | Remote Confirmation
    v
Git Tool
    |
    v
Workflow Engine
```

## 26.3 Success Criteria

Push success requires:

* Remote accepted the update
* Expected branch was updated
* Remote commit reference is confirmed
* No authentication failure occurred
* No protected branch rejection occurred

## 26.4 Failure Conditions

* Invalid credentials
* Missing token
* Remote unavailable
* Non-fast-forward rejection
* Protected branch rejection
* Network timeout
* Wrong remote
* Wrong branch
* Permission denied

## 26.5 Interaction Rules

* Local commit success does not imply push success.
* Push failure preserves the local commit.
* Authentication secrets are not logged.
* The Human is told the exact remote status.
* Retry does not use plaintext passwords.

---

# 27. Knowledge Capture Scenario

## 27.1 Purpose

Convert validated engineering outcomes into durable, governed Knowledge.

## 27.2 Candidates

Knowledge candidates include:

* Approved architecture decisions
* ADRs
* Validated design patterns
* Reusable implementation patterns
* Confirmed Tool usage procedures
* Lessons from repeated failures
* Validated recovery procedures
* Approved security decisions
* Confirmed environment constraints

## 27.3 Sequence

```text
Workflow Engine
    |
    | Validated Outcome
    v
Memory Manager
    |
    | Working Record
    v
Knowledge Capture Process
    |
    | Candidate
    | Provenance
    | Rationale
    | Validation
    v
Human or Policy Approval
    |
    +--> Reject
    |
    +--> Approve
            |
            v
    Knowledge Manager
            |
            | Store and Index
            v
    KnowledgeCaptured
```

## 27.4 Capture Inputs

* Source Task
* Source Workflow
* Source execution results
* Related documents
* Human approval
* Capture rationale
* Security classification
* Retention policy
* Superseded Knowledge reference

## 27.5 Failure Conditions

* Missing provenance
* Unvalidated source
* Human rejection
* Duplicate Knowledge
* Unauthorized content
* Indexing failure
* Storage failure
* Sensitive data policy violation

## 27.6 Interaction Rules

* Raw model output is not Knowledge.
* Failed execution is not automatically a lesson.
* Source references are preserved.
* Knowledge may be superseded but not silently overwritten.
* Indexing failure does not destroy the source record.
* Knowledge changes are auditable.

---

# 28. Memory Capture Interaction

## 28.1 Purpose

Preserve operational context required for ongoing work.

## 28.2 Sequence

```text
Task / Workflow / Execution / Reasoning
    |
    | Contextual Result
    v
Memory Manager
    |
    | Classify scope
    | Apply retention
    | Redact sensitive values
    | Store
    v
MemoryStored
```

## 28.3 Memory Scopes

* Invocation
* Session
* Conversation
* Task
* Workflow
* Project

## 28.4 Typical Memory Content

* Recent Human instructions
* Current Task summary
* Current Workflow progress
* Recent build output
* Recent Tool failures
* Reasoning summaries
* Current blockers
* Recent decisions awaiting approval

## 28.5 Interaction Rules

* Memory has bounded retention.
* Sensitive content may be excluded.
* Memory may be summarized.
* Expired Memory is not returned.
* Memory does not override authoritative documents.
* Knowledge promotion is explicit.

---

# 29. Cancellation Interaction

## 29.1 Purpose

Stop active work while preserving valid state and diagnostics.

## 29.2 Sequence

```text
Human
    |
    | CancelTask
    v
Task Manager
    |
    | Record cancellation intent
    | Publish TaskCancellationRequested
    v
Workflow Engine
    |
    | Stop new Step dispatch
    | Cancel active Steps
    v
Execution Engine
    |
    | Signal cancellation
    v
Tool Host
    |
    v
Tool
    |
    | Attempt cancellation
```

## 29.3 Cancellation Outcomes

* Cancelled before execution
* Cancelled during execution
* Cancellation pending
* Tool cannot cancel immediately
* External operation completed before cancellation
* Cancellation failed
* Workflow suspended for recovery

## 29.4 Interaction Rules

* Cancellation is not failure.
* Completed work remains recorded.
* Partial external effects are reported.
* Compensation may be required.
* Cancellation does not erase audit history.
* Task status is updated only by the Task Manager.

---

# 30. Timeout Interaction

## 30.1 Purpose

Bound external and long-running operations.

## 30.2 Sequence

```text
Execution Engine
    |
    | Start timeout
    v
Tool Invocation
    |
    +--> Completes before timeout
    |
    +--> Timeout reached
            |
            v
        Signal cancellation
            |
            v
        Classify Timeout
            |
            v
        Workflow Engine
```

## 30.3 Interaction Rules

* Timeout and cancellation are distinct.
* Timeout duration is recorded.
* A timed-out process may require forced termination.
* External side effects may still have occurred.
* Retry after timeout requires idempotency analysis.
* Timeout policy belongs to execution configuration.

---

# 31. Recovery Interaction

## 31.1 Purpose

Resume or repair a Workflow after failure.

## 31.2 Recovery Options

* Retry the same Step
* Retry with modified input
* Select another Tool
* Rebuild Context
* Repeat reasoning
* Replan
* Skip an optional Step
* Execute compensation
* Pause for Human review
* Fail the Workflow

## 31.3 Sequence

```text
Workflow Step Failure
    |
    v
Workflow Engine
    |
    | Evaluate recovery policy
    |
    +--> Retry
    +--> Replan
    +--> Compensate
    +--> Human Review
    +--> Fail Workflow
```

## 31.4 Interaction Rules

* Recovery preserves failure history.
* Recovery cannot bypass approval.
* Recovery cannot increase privileges.
* Recovery state is durable.
* The same failed action is not repeated indefinitely.
* Uncertain external state requires inspection before retry.

---

# 32. Progress Reporting Interaction

## 32.1 Purpose

Provide useful, traceable progress to the Human without exposing unnecessary implementation detail.

## 32.2 Progress Sources

* Task Manager
* Context Manager
* Reasoning Engine
* Planner
* Workflow Engine
* Execution Engine
* Tool Host

## 32.3 Progress Information

* Current phase
* Current Workflow Step
* Completed Steps
* Pending Steps
* Current attempt
* Current Tool
* Blocker
* Approval requirement
* Failure summary
* Recovery action

## 32.4 Interaction Rules

* Progress must not claim completion before confirmation.
* Tool output is summarized where appropriate.
* Sensitive values are redacted.
* Repeated identical progress notifications should be suppressed.
* Progress uses Task and Workflow correlation.

---

# 33. Human Review Interaction

## 33.1 Purpose

Present the completed engineering outcome for Human acceptance or further direction.

## 33.2 Sequence

```text
Workflow Engine
    |
    | Completion Result
    v
Task Manager
    |
    | Task outcome
    v
Human
    |
    +--> Accept
    +--> Request Changes
    +--> Reject
    +--> Create Follow-up Task
```

## 33.3 Review Package

The Human review package should include:

* Task objective
* Plan summary
* Changed artifacts
* Build result
* Test result
* Tool results
* Warnings
* Failures and recoveries
* Git commit or push result
* Remaining risks
* Knowledge capture proposals
* Final acceptance criteria status

## 33.4 Interaction Rules

* Completion does not imply Human acceptance.
* Partial completion is explicit.
* Unverified results are marked.
* Follow-up work becomes a new or child Task.
* Human review decisions are auditable.

---

# 34. Event Interaction Model

## 34.1 Event Publication

The component that owns a state change publishes the corresponding event.

Examples:

| Event                | Publisher         |
| -------------------- | ----------------- |
| `TaskCreated`        | Task Manager      |
| `ContextPrepared`    | Context Manager   |
| `ReasoningCompleted` | Reasoning Engine  |
| `PlanCreated`        | Planner           |
| `WorkflowStarted`    | Workflow Engine   |
| `ExecutionCompleted` | Execution Engine  |
| `ToolRegistered`     | Tool Host         |
| `MemoryStored`       | Memory Manager    |
| `KnowledgeCaptured`  | Knowledge Manager |

## 34.2 Event Consumption

A subscriber:

* Validates the event
* Checks idempotency
* Preserves correlation
* Handles failure independently
* Does not assume event order unless guaranteed
* Does not mutate the publisher's state directly

## 34.3 Delivery Failure

```text
Publisher
    |
    v
Event Bus
    |
    +--> Subscriber Success
    |
    +--> Subscriber Failure
            |
            +--> Retry
            +--> Dead Letter
            +--> Diagnostic Event
```

## 34.4 Event Rules

* Events represent completed facts.
* Event names use past tense.
* Event payloads are immutable.
* Event schemas are versioned.
* Sensitive payloads are minimized.
* Event delivery semantics are explicit.
* Event failures do not silently disappear.

---

# 35. Interaction Security Rules

1. Human approval is required where policy defines it.
2. AI output is untrusted.
3. Tool output is untrusted.
4. External content is untrusted.
5. Secrets are never placed in normal prompts, logs, or events.
6. Frontier context disclosure is explicit.
7. Tool invocation follows least privilege.
8. Filesystem paths are validated.
9. Process execution is bounded.
10. Remote Git operations require authenticated authority.
11. Protected branch rules are preserved.
12. Knowledge capture requires governance.
13. Memory is isolated by scope.
14. Audit records preserve privileged-operation history.
15. Model-generated Tool instructions do not bypass execution policy.

---

# 36. Interaction Performance Rules

* Long-running operations support cancellation.
* External operations support timeout.
* Context retrieval is bounded.
* AI invocation respects token and concurrency limits.
* Local AI execution respects GPU and memory constraints.
* Tool output uses streaming or bounded buffering.
* Workflow concurrency is bounded.
* Event queues support backpressure.
* Progress reporting avoids excessive noise.
* Retry is bounded.
* Large artifacts are referenced rather than copied unnecessarily.

---

# 37. Interaction Consistency Rules

## 37.1 Idempotency

Commands that may be retried should support idempotency where possible.

Examples:

* Event delivery
* Context retrieval
* Tool health query
* Read-only repository inspection
* Knowledge index rebuild

Non-idempotent operations require explicit retry controls.

Examples:

* Git commit
* Git push
* File deletion
* External publishing
* Presentation overwrite

## 37.2 Optimistic Concurrency

Durable state updates should detect concurrent modification.

Examples:

* Task update
* Workflow transition
* Plan approval
* Knowledge version update
* Repository file update

## 37.3 Duplicate Handling

Duplicate Commands or Events must not create duplicate side effects unless explicitly allowed.

## 37.4 Ordering

Ordering guarantees must be explicit.

A component must not assume global event order.

---

# 38. Interaction Constraints

1. The Task Manager does not reason or execute.
2. The Context Manager does not select AI providers.
3. The Reasoning Engine does not write project files.
4. The Planner does not invoke Tools.
5. The Workflow Engine does not call Tool implementations.
6. The Execution Engine does not own Workflow state.
7. The Tool Host does not create Execution Plans.
8. Tools do not communicate directly.
9. Memory does not become Knowledge automatically.
10. Knowledge does not replace authoritative source documents.
11. Frontier AI does not bypass Human or policy approval.
12. Model output does not bypass validation.
13. A local commit does not imply a successful remote push.
14. Failure is never reported as success.
15. Cancellation is distinct from failure.
16. Timeout is distinct from cancellation.
17. Recovery preserves original failure history.
18. Human authority remains final.

---

# 39. Traceability

## 39.1 Derived From

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`

## 39.2 Referenced By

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
* Future Specification documents
* Future API documents
* Implementation projects

---

# 40. References

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
