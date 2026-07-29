# 0340-ToolModel.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Document     | Tool Model                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| Document ID  | DOM-0340                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| Version      | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| Owner        | Agent09 Domain Team                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md`, `docs/02-architecture/0270-DeploymentArchitecture.md`, `docs/02-architecture/0280-ExtensionArchitecture.md`, `docs/02-architecture/0290-SecurityArchitecture.md`, `docs/03-Domain/0300-DomainOverview.md`, `docs/03-Domain/0310-TaskModel.md`, `docs/03-Domain/0320-WorkflowModel.md`, `docs/03-Domain/0330-ExecutionModel.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |

---

# 1. Purpose

This document defines the Agent09 Tool Domain model.

It establishes:

* Tool identity
* Tool registration
* Tool lifecycle
* Tool trust
* Tool permissions
* Tool capabilities
* capability contracts
* capability versions
* Tool health
* Tool availability
* Tool compatibility
* Tool resolution
* Tool Invocation
* Tool Invocation lifecycle
* invocation input
* invocation output
* progress
* timeout
* cancellation
* idempotency
* side effects
* external-state uncertainty
* local Tools
* remote Tools
* remote Tool Workers
* MCP Tools
* process-isolated Tools
* desktop automation Tools
* error normalization
* result normalization
* security
* audit
* concurrency
* persistence
* Domain Events
* commands
* queries
* invariants

The Tool Model is the authoritative Domain definition of how Agent09 represents executable capabilities and their invocations.

---

# 2. Scope

This document covers:

* Tool Registration Aggregate
* Tool Invocation Aggregate
* Tool identity
* extension identity
* Tool instance identity
* capability descriptors
* capability requirements
* Tool lifecycle states
* Tool health states
* Tool trust states
* permission declarations
* operational availability
* capability resolution observations
* invocation preparation
* invocation dispatch
* progress reporting
* cancellation
* timeout
* result normalization
* failure normalization
* external references
* remote worker association
* local process association
* desktop session association
* MCP association
* concurrency
* leases
* restart recovery
* archival
* security and audit rules

This document does not define:

* Exact C# interfaces
* exact Tool protocol
* exact MCP SDK
* exact process-runner implementation
* exact remote worker transport
* exact dependency-injection registration
* exact manifest format
* exact package format
* exact database schema
* exact health-check protocol
* exact retry implementation
* exact sandbox technology
* exact Tool marketplace
* exact extension-loading mechanism

Those details belong to Specification, API, Development, Deployment, Security, and ADR documents.

---

# 3. Tool Domain Intent

A Tool is a controlled implementation of one or more executable capabilities.

A Tool is not:

* a Workflow
* a Workflow Step
* an Execution
* an Execution Attempt
* an AI model
* a generic service locator
* an unrestricted shell
* a direct Domain-state mutator
* a source of authority
* a security policy
* a Human approval mechanism

A Tool performs bounded external work and reports normalized observations.

---

# 4. Tool Definition

A Tool is a registered, versioned, permission-declaring implementation of one or more capabilities.

A Tool may interact with:

* repository
* filesystem
* operating-system process
* compiler
* test runner
* Git
* GitHub
* Visual Studio
* PowerPoint
* desktop session
* screenshot API
* image processor
* artifact store
* MCP server
* remote worker
* external service

A Tool remains outside the Core Domain ownership boundary.

---

# 5. Tool Domain Overview

```text id="tool001"
Workflow Step
    |
    | Capability Requirement
    v
Execution
    |
    v
Tool Host
    |
    | Resolve Capability
    v
Tool Registration
    |
    v
Tool Invocation
    |
    v
External Operation
    |
    v
Normalized Tool Result
```

The Workflow and Execution layers depend on capabilities.

They do not depend on concrete Tool implementations.

---

# 6. Primary Aggregates

The Tool Domain contains two principal Aggregates:

| Aggregate                   | Root               | Responsibility                                                       |
| --------------------------- | ------------------ | -------------------------------------------------------------------- |
| Tool Registration Aggregate | `ToolRegistration` | Tool identity, capabilities, trust, lifecycle, health, compatibility |
| Tool Invocation Aggregate   | `ToolInvocation`   | One bounded Tool operation and its result                            |

These Aggregates are coordinated by the Tool Host and Application services.

---

# 7. Tool Registration Aggregate

## 7.1 Aggregate Root

`ToolRegistration`

## 7.2 Aggregate Members

The Tool Registration Aggregate may contain:

* Tool Capability Registration
* Tool Permission Declaration
* Tool Platform Requirement
* Tool Dependency Declaration
* Tool Health Observation
* Tool Trust Decision
* Tool Compatibility Record
* Tool Instance Reference
* Tool Lifecycle Transition
* Worker Association
* Tool Configuration Reference

## 7.3 Aggregate Boundary

The Tool Registration Aggregate owns:

* Tool identity
* Tool version
* extension identity
* registration identity
* registered capabilities
* capability versions
* declared permissions
* lifecycle state
* health state
* trust state
* compatibility state
* platform requirements
* worker association
* availability decision
* registration version
* transition history

It does not own:

* Execution state
* Workflow state
* Tool Invocation state
* extension package content
* worker lifecycle
* operating-system process
* external application state
* secrets
* project authorization

---

# 8. Tool Registration Responsibilities

The Tool Registration Aggregate is responsible for:

1. Preserving Tool identity.
2. Preserving Tool version.
3. Preserving extension identity.
4. Registering capability descriptors.
5. Registering permission declarations.
6. Registering platform requirements.
7. Recording compatibility.
8. Recording trust.
9. Recording lifecycle state.
10. Recording health observations.
11. Determining logical availability.
12. Preserving worker association.
13. Preventing blocked Tool activation.
14. Preventing incompatible Tool availability.
15. Preventing duplicate identity ambiguity.
16. Producing Tool registration Domain Events.
17. Enforcing optimistic concurrency.
18. Preserving transition history.
19. Supporting deactivation and removal.
20. Preserving historical readability.

---

# 9. Tool Identity

## 9.1 Tool ID

Every Tool implementation family has one stable Tool ID.

Illustrative logical forms:

```text id="tool002"
agent09.tool.git
agent09.tool.build
agent09.tool.visualstudio
agent09.tool.powerpoint
agent09.tool.screenshot
agent09.tool.imagecompare
agent09.tool.filesystem
agent09.tool.mcp
```

The exact naming format belongs to Specification.

## 9.2 Tool Instance ID

Multiple configured instances of one Tool may exist.

Examples:

* multiple GitHub accounts
* multiple remote Build Workers
* multiple MCP servers
* multiple Windows desktop workers
* multiple repository-scoped Tool instances

Each instance receives a Tool Instance ID.

## 9.3 Registration ID

A registration record may use a Registration ID to identify one registered Tool instance and version.

## 9.4 Identity Rules

* Tool ID identifies implementation family.
* Tool Instance ID identifies configured deployment.
* Tool version identifies implementation release.
* Registration ID identifies one registration record.
* file name does not define identity.
* executable path does not define identity.
* endpoint address does not define identity.
* identity remains preserved in invocation history.

---

# 10. Extension Identity Relationship

A Tool may be provided by an extension.

The Tool Registration records:

* Extension ID
* Extension Instance ID
* extension version
* package hash
* publisher
* trust level

Tool identity and extension identity are related but not identical.

One extension may provide multiple Tools.

---

# 11. Capability

A capability is a provider-neutral description of executable behavior.

Examples:

* repository inspect
* repository diff
* repository commit
* repository push
* build compile
* test execute
* file create
* file update
* presentation open
* presentation navigate
* presentation save
* screen capture
* image compare
* artifact transform
* external issue inspect

---

# 12. Capability ID

Every capability has a stable Capability ID.

Illustrative forms:

```text id="tool003"
repository.inspect
repository.diff
repository.commit
repository.push
build.compile
test.execute
filesystem.read
filesystem.write
presentation.open
presentation.navigate
presentation.save
screen.capture
image.compare
```

A Capability ID represents semantics, not a concrete Tool method name.

---

# 13. Capability Descriptor

A Capability Descriptor includes:

* Capability ID
* capability version
* display name
* description
* input contract reference
* output contract reference
* side-effect classification
* idempotency classification
* cancellation support
* timeout support
* progress support
* required permissions
* supported platforms
* expected artifacts
* external-state behavior
* security classification
* deprecation state

---

# 14. Capability Version

Capability semantics are versioned independently of Tool implementation versions.

A Tool version may implement:

* one capability version
* multiple compatible capability versions
* multiple unrelated capabilities

## 14.1 Version Rules

* capability version is explicit.
* incompatible major version is rejected.
* optional additive fields may remain compatible.
* changed side-effect meaning is breaking.
* changed idempotency meaning is breaking.
* changed permission meaning may be breaking.
* active invocations preserve the version used.

---

# 15. Capability Input Contract

A capability input contract defines normalized input.

It may include:

* target reference
* repository reference
* branch reference
* path reference
* artifact reference
* command arguments
* timeout
* acceptance criteria
* approval reference
* classification
* correlation
* idempotency key

## 15.1 Input Rules

* provider-specific SDK types are prohibited.
* input is validated before invocation.
* secret values are not persisted in the contract.
* paths are canonicalized.
* target scope is explicit.
* input version is explicit.
* optional fields have defined semantics.

---

# 16. Capability Output Contract

A capability output contract defines normalized output.

It may include:

* result summary
* status
* artifact references
* external references
* structured data
* warnings
* metrics
* verification requirements
* failure classification
* external-state classification

## 16.1 Output Rules

* output is untrusted.
* provider-specific output is normalized.
* secret values are prohibited.
* large content is referenced.
* output version is explicit.
* missing required field is invalid.
* success status does not bypass verification.

---

# 17. Capability Side-Effect Classification

A capability declares its side-effect class.

Possible classes:

| Class             | Meaning                                           |
| ----------------- | ------------------------------------------------- |
| `ReadOnly`        | Does not intentionally mutate external state      |
| `DerivedWrite`    | Writes derived or temporary output                |
| `WorkspaceWrite`  | Modifies project workspace                        |
| `RepositoryWrite` | Modifies repository metadata or history           |
| `RemoteWrite`     | Modifies a remote external system                 |
| `Destructive`     | Deletes, overwrites, or irreversibly changes data |
| `Privileged`      | Requires elevated authority                       |
| `Unknown`         | Side effect cannot be safely classified           |

## 17.1 Rules

* side-effect class is explicit.
* Tool declaration is validated.
* unknown is treated conservatively.
* side-effect class influences approval.
* side-effect class influences retry.
* side-effect class does not itself grant permission.

---

# 18. Capability Idempotency

A capability declares:

* `Idempotent`
* `ConditionallyIdempotent`
* `NonIdempotent`
* `Unknown`

Examples:

| Capability         | Typical Classification  |
| ------------------ | ----------------------- |
| repository inspect | Idempotent              |
| file read          | Idempotent              |
| image compare      | Idempotent              |
| build compile      | ConditionallyIdempotent |
| screenshot capture | ConditionallyIdempotent |
| repository commit  | NonIdempotent           |
| repository push    | NonIdempotent           |
| file delete        | NonIdempotent           |
| package publish    | NonIdempotent           |

The final invocation decision may refine Tool-declared idempotency using actual input scope.

---

# 19. Capability Permission Declaration

A capability may declare permissions such as:

* repository read
* repository write
* branch write
* filesystem read
* filesystem write
* process execution
* network outbound
* network inbound
* desktop automation
* screenshot capture
* secret reference use
* artifact read
* artifact write
* remote worker use

Permission declaration is not permission grant.

---

# 20. Tool Lifecycle State

The baseline Tool lifecycle states are:

| State           | Meaning                                                 |
| --------------- | ------------------------------------------------------- |
| `Discovered`    | Tool metadata was found                                 |
| `Inspecting`    | Descriptor is being inspected                           |
| `Validating`    | Identity, compatibility, and policy are being validated |
| `AwaitingTrust` | Trust decision is required                              |
| `Registered`    | Tool is registered but not initialized                  |
| `Initializing`  | Tool initialization is running                          |
| `Available`     | Tool may receive eligible invocations                   |
| `Degraded`      | Tool remains partially usable                           |
| `Unavailable`   | Tool cannot receive normal invocations                  |
| `Stopping`      | Tool shutdown is in progress                            |
| `Stopped`       | Tool stopped normally                                   |
| `Blocked`       | Policy prohibits use                                    |
| `Invalid`       | Tool descriptor or implementation is invalid            |
| `Failed`        | Tool lifecycle operation failed                         |
| `Removed`       | Tool is no longer registered                            |

---

# 21. Tool Lifecycle

```text id="tool004"
Discovered
    |
    v
Inspecting
    |
    v
Validating
    |
    +--> Invalid
    +--> Blocked
    +--> AwaitingTrust
    |        |
    |        +--> Registered
    |        +--> Blocked
    |
    +--> Registered
             |
             v
        Initializing
             |
             +--> Available
             |       |
             |       +--> Degraded
             |       |       |
             |       |       +--> Available
             |       |       +--> Unavailable
             |       |
             |       +--> Unavailable
             |       +--> Stopping
             |
             +--> Failed

Stopping
    |
    +--> Stopped
    +--> Failed

Stopped
    |
    +--> Initializing
    +--> Removed
```

---

# 22. Discovered State

A Tool in `Discovered`:

* has been found by discovery
* is not trusted
* is not registered
* is not available
* cannot receive invocation

Discovery alone grants no authority.

---

# 23. Inspecting State

Inspection may read:

* Tool descriptor
* extension descriptor
* package metadata
* version
* capability declarations
* permission declarations
* platform requirements
* signature metadata
* package hash

Inspection should avoid executing Tool code where practical.

---

# 24. Validating State

Validation checks:

* Tool identity
* Tool version
* capability contracts
* compatibility
* extension identity
* package integrity
* platform support
* dependency availability
* permission declarations
* configuration schema
* security policy
* duplicate identity conflicts

---

# 25. AwaitingTrust State

A Tool enters `AwaitingTrust` when:

* publisher is unknown
* signature requires review
* requested permissions are sensitive
* in-process loading requires approval
* remote worker trust is unresolved
* package source is not preapproved

The Tool cannot initialize while trust is unresolved.

---

# 26. Registered State

A Tool in `Registered`:

* has valid identity
* has valid capability declarations
* has known trust
* has known compatibility
* is not yet initialized
* cannot receive normal invocation

---

# 27. Initializing State

Initialization may include:

* load configuration
* resolve secret references
* validate executable
* start child process
* connect endpoint
* connect remote worker
* initialize desktop automation
* perform health check
* register runtime capabilities

Initialization is bounded by timeout.

---

# 28. Available State

A Tool in `Available`:

* is initialized
* is trusted sufficiently
* is compatible
* has acceptable health
* may participate in capability resolution
* remains subject to per-invocation authorization

Available does not mean universally permitted.

---

# 29. Degraded State

A Tool in `Degraded` may provide only part of its capability set or may exhibit reduced reliability.

Examples:

* one capability unavailable
* remote worker high latency
* one dependency unavailable
* desktop application partially responsive
* package source temporarily unavailable

## 29.1 Degraded Rules

* available capabilities are explicit.
* unavailable capabilities are excluded from normal resolution.
* degradation reason is recorded.
* policy decides whether degraded use is allowed.
* degradation does not grant fallback permission.

---

# 30. Unavailable State

A Tool in `Unavailable` cannot receive normal invocation.

Causes may include:

* failed health check
* missing dependency
* worker disconnected
* application unavailable
* expired credential
* process crash
* endpoint unreachable
* resource exhaustion

Unavailable is not the same as Blocked.

---

# 31. Stopping and Stopped States

Stopping prevents new invocation and coordinates:

* active invocation drain
* cancellation
* process shutdown
* connection close
* resource cleanup
* health deregistration

Stopped Tool may later initialize again.

---

# 32. Blocked State

A Tool is `Blocked` when policy prohibits use.

Causes may include:

* revoked trust
* malicious package
* invalid signature
* prohibited permission
* known vulnerability
* unapproved network destination
* unauthorized worker

Blocked Tool cannot initialize or receive invocation.

---

# 33. Invalid State

A Tool is `Invalid` when:

* descriptor is malformed
* identity conflicts
* capability contract is invalid
* required metadata is missing
* package integrity fails
* version is incompatible

Invalid Tool cannot become available without corrected registration.

---

# 34. Failed State

A Tool lifecycle operation may fail during:

* initialization
* health setup
* process startup
* connection
* dependency resolution
* shutdown

A failed Tool may be revalidated or reinitialized according to policy.

---

# 35. Removed State

Removal means the Tool is no longer registered for new work.

Historical records preserve:

* Tool ID
* version
* capability
* extension identity
* invocation history
* result history

---

# 36. Tool Lifecycle Transition Rules

1. Discovered Tool cannot invoke.
2. Invalid Tool cannot register.
3. Blocked Tool cannot initialize.
4. Registered Tool is not automatically available.
5. Initializing Tool cannot receive normal invocation.
6. Available Tool must have valid trust.
7. Unavailable Tool cannot resolve normally.
8. Stopping Tool receives no new invocation.
9. Removed Tool remains historically identifiable.
10. Lifecycle history is immutable.

---

# 37. Tool Trust

Baseline trust levels are:

| Trust Level  | Meaning                                        |
| ------------ | ---------------------------------------------- |
| `BuiltIn`    | Distributed and maintained with Agent09        |
| `Trusted`    | Explicitly approved                            |
| `Restricted` | Approved with limited permissions or isolation |
| `Untrusted`  | Requires strong isolation and limited scope    |
| `Blocked`    | Use is prohibited                              |
| `Unknown`    | Trust has not been decided                     |

---

# 38. Trust Decision

A Trust Decision may include:

* Tool ID
* Tool version
* extension identity
* package hash
* publisher
* trust level
* reviewer
* rationale
* permission restrictions
* isolation requirement
* expiration
* timestamp

Trust decision is immutable.

A new decision may supersede the prior decision.

---

# 39. Trust Rules

* discovery does not imply trust.
* signature does not imply unrestricted trust.
* BuiltIn does not imply unlimited permission.
* untrusted Tool does not run in-process.
* revoked trust removes Tool from normal resolution.
* trust is version- and package-sensitive where applicable.
* trust does not replace per-project authorization.

---

# 40. Tool Compatibility

Compatibility is evaluated across:

* Agent09 version
* Tool contract version
* capability version
* operating system
* CPU architecture
* runtime
* external application version
* remote worker protocol
* configuration schema
* security policy
* artifact format

---

# 41. Compatibility Record

A Compatibility Record may contain:

* dimension
* required version
* observed version
* result
* severity
* rationale
* timestamp

Compatibility result may be:

* Compatible
* CompatibleWithLimitations
* Incompatible
* Unknown

---

# 42. Tool Health

Tool health describes operational fitness.

Baseline health states are:

| Health State | Meaning                               |
| ------------ | ------------------------------------- |
| `Healthy`    | Expected capabilities are operational |
| `Degraded`   | Partial or reduced operation          |
| `Unhealthy`  | Normal invocation should not occur    |
| `Unknown`    | Health is not known                   |
| `Stale`      | Last health observation is too old    |

---

# 43. Health Observation

A Health Observation may include:

* Tool ID
* Tool Instance ID
* observed timestamp
* health state
* available capabilities
* degraded capabilities
* dependency health
* worker health
* latency
* queue depth
* resource condition
* failure summary

Health observation is not authoritative external truth.

---

# 44. Health Rules

* health checks are bounded.
* health observation has freshness.
* stale health is explicit.
* health does not grant permission.
* one healthy capability does not imply all capabilities are healthy.
* invocation failure may update health.
* health recovery is explicit.
* Tool Host may remove unhealthy Tool from resolution.

---

# 45. Tool Availability

Logical availability is determined from:

* lifecycle state
* health
* trust
* compatibility
* platform
* capability presence
* worker state
* configuration
* policy

A Tool is normally resolvable only when:

* lifecycle is `Available` or permitted `Degraded`
* health is acceptable
* trust is sufficient
* compatibility passes
* requested capability is available

---

# 46. Tool Permission Model

Tool permission categories may include:

* repository read
* repository write
* filesystem read
* filesystem write
* process execution
* network outbound
* network inbound
* desktop automation
* screenshot capture
* secret reference access
* artifact read
* artifact write
* remote worker access
* protected branch operation
* destructive operation

---

# 47. Permission Scope

Permission is scoped by:

* project
* repository
* branch
* path
* capability
* Tool ID
* Tool Instance ID
* worker
* host
* environment
* network destination
* data classification
* duration
* approval

---

# 48. Permission Rules

* permission is denied by default.
* declaration is not grant.
* authorization occurs per invocation.
* Tool cannot broaden scope.
* secret access is separately controlled.
* protected branch operation requires approval.
* destructive operation may require stronger approval.
* permission denial is explicit.
* permission increase is auditable.

---

# 49. Tool Configuration

Tool configuration is scoped by Tool Instance ID.

It may include:

* executable path
* endpoint
* timeout defaults
* worker reference
* platform options
* capability enablement
* resource limits
* secret references
* allowed roots
* allowed network destinations

## 49.1 Configuration Rules

* configuration is typed.
* invalid configuration prevents availability.
* secrets remain references.
* Tool receives only its own configuration scope.
* security-sensitive changes may require revalidation.
* configuration version is preserved.

---

# 50. Tool Dependency

A Tool may depend on:

* executable
* application
* runtime
* SDK
* network endpoint
* remote worker
* operating-system feature
* secret provider
* artifact store

Dependencies are declared.

A missing required dependency prevents normal availability.

---

# 51. Tool Platform Requirement

Platform requirements may include:

* operating system
* architecture
* desktop session
* GPU
* external application
* runtime version
* interactive user context
* filesystem type

Platform requirement is evaluated before availability and invocation.

---

# 52. Local Tool

A Local Tool runs on the same host or local process boundary as the Tool Host.

Possible forms:

* in-process trusted implementation
* child process
* local HTTP service
* Unix socket
* named pipe
* standard input and output

Local placement does not imply trusted output.

---

# 53. Remote Tool

A Remote Tool executes through a remote Tool Worker or approved service.

It requires:

* authenticated endpoint
* authorized capability
* secure transport
* protocol compatibility
* correlation
* timeout
* result normalization
* external-state recovery

---

# 54. Desktop Automation Tool

A desktop automation Tool interacts with:

* Visual Studio
* PowerPoint
* browser
* desktop window
* screenshot system

It may require:

* interactive session
* dedicated user
* exclusive application lock
* modal-dialog handling
* application version validation
* screen privacy controls

---

# 55. MCP Tool

An MCP Tool is exposed by an MCP server and normalized into an Agent09 capability.

MCP Tool metadata is untrusted.

It requires:

* endpoint trust
* Tool descriptor validation
* input schema validation
* output validation
* permission mapping
* timeout
* cancellation where supported
* audit
* project scope

MCP does not bypass Tool Host policy.

---

# 56. Remote Tool Worker

A Remote Tool Worker hosts one or more Tools.

The worker has:

* Worker ID
* host identity
* operating system
* architecture
* Agent09 protocol version
* Tool versions
* capabilities
* trust state
* health state
* project scope
* resource limits

---

# 57. Worker Association

A Tool Registration may reference one or more eligible workers.

Worker selection may consider:

* platform
* Tool version
* capability version
* trust
* health
* project scope
* resource availability
* desktop session
* repository availability

---

# 58. Worker Trust

Worker trust is separate from Tool trust.

A trusted Tool on an untrusted worker is not normally usable.

A Worker Trust Decision may include:

* Worker ID
* machine identity
* certificate identity
* operating system
* installed Tool inventory
* security posture
* reviewer
* scope
* expiration

---

# 59. Worker Health

Worker health may include:

* connectivity
* heartbeat
* CPU
* memory
* disk
* desktop session
* application availability
* Tool availability
* queue depth
* last failure

Worker disconnect does not prove an active operation failed.

---

# 60. Tool Resolution

Tool resolution selects an eligible Tool implementation for a capability requirement.

Resolution belongs to the Tool Host/Application boundary.

The Domain represents its inputs and observations.

---

# 61. Tool Resolution Inputs

Resolution may consider:

* Capability ID
* capability version
* project
* repository
* branch
* platform
* side-effect class
* idempotency requirement
* trust requirement
* permission
* approval
* Tool lifecycle
* Tool health
* worker health
* Local First policy
* latency
* cost
* resource availability

---

# 62. Tool Resolution Result

A resolution result may be:

* Resolved
* NoCompatibleTool
* NoAuthorizedTool
* NoHealthyTool
* ApprovalRequired
* PlatformUnavailable
* Ambiguous
* Blocked
* Deferred

A resolved result includes:

* Tool ID
* Tool Instance ID
* Tool version
* capability version
* worker
* trust observation
* health observation
* rationale
* timestamp

---

# 63. Resolution Rules

1. capability compatibility is required.
2. authorization is required.
3. approval is required where applicable.
4. blocked Tool is excluded.
5. unavailable Tool is excluded.
6. degraded Tool use follows policy.
7. Local First may influence preference.
8. security cannot be weakened by fallback.
9. ambiguous resolution fails explicitly.
10. resolution history is preserved.

---

# 64. Fallback Resolution

Fallback may select another Tool when:

* primary Tool becomes unavailable
* health degrades
* worker disconnects
* dependency fails
* policy permits substitution

Fallback must preserve:

* capability semantics
* side-effect class
* authorization
* approval
* trust requirement
* data-classification policy

---

# 65. Tool Registration Commands

Baseline registration commands include:

* DiscoverTool
* InspectTool
* ValidateTool
* RecordToolTrustDecision
* RegisterTool
* InitializeTool
* MarkToolAvailable
* MarkToolDegraded
* MarkToolUnavailable
* RecordToolHealth
* StopTool
* MarkToolStopped
* BlockTool
* UnblockTool
* MarkToolInvalid
* MarkToolFailed
* RemoveTool
* RegisterToolCapability
* DisableToolCapability
* UpdateToolCompatibility
* AssociateToolWorker
* DisassociateToolWorker

---

# 66. DiscoverTool Command

Records discovered metadata without activating Tool code.

Inputs may include:

* descriptor reference
* extension reference
* package reference
* endpoint reference
* discovery source
* timestamp

Result:

* Tool Registration enters `Discovered`
* ToolDiscovered Event

---

# 67. ValidateTool Command

Validation evaluates:

* descriptor
* identity
* capability contracts
* version
* compatibility
* package integrity
* permissions
* platform
* dependencies
* trust requirements

Result may be:

* Registered
* AwaitingTrust
* Invalid
* Blocked

---

# 68. RecordToolTrustDecision Command

Preconditions:

* actor authorized
* Tool identity and version known
* package hash known where applicable
* decision rationale exists

Result:

* trust decision recorded
* ToolTrustDecisionRecorded Event
* Tool may proceed or become Blocked

---

# 69. InitializeTool Command

Preconditions:

* Tool is `Registered` or `Stopped`
* trust valid
* compatibility valid
* configuration valid
* dependencies available
* expected version matches

Result:

* Tool becomes `Initializing`
* runtime initialization begins

---

# 70. MarkToolAvailable Command

Preconditions:

* initialization succeeded
* health acceptable
* trust valid
* required capabilities initialized
* expected version matches

Result:

* Tool becomes `Available`
* ToolBecameAvailable Event

---

# 71. MarkToolDegraded Command

Inputs:

* degradation reason
* affected capabilities
* remaining capabilities
* health evidence

Result:

* Tool becomes `Degraded`
* ToolBecameDegraded Event

---

# 72. MarkToolUnavailable Command

Inputs:

* unavailability reason
* health evidence
* expected duration where known

Result:

* Tool becomes `Unavailable`
* new invocation stops
* active invocation handling remains separate

---

# 73. BlockTool Command

Blocking may occur because of:

* revoked trust
* known vulnerability
* invalid package
* malicious behavior
* prohibited permission
* security incident

Blocked Tool cannot participate in resolution.

---

# 74. RemoveTool Command

Removal requires:

* actor authorization
* no unsafe active invocation or explicit handling
* historical identity preservation
* expected version

Result:

* Tool becomes `Removed`
* ToolRemoved Event

---

# 75. Tool Registration Queries

Baseline queries include:

* GetToolRegistration
* GetToolLifecycleState
* GetToolCapabilities
* GetToolPermissions
* GetToolTrust
* GetToolHealth
* GetToolCompatibility
* GetAvailableTools
* GetToolsByCapability
* GetToolsByWorker
* GetBlockedTools
* GetUnavailableTools
* GetDegradedTools
* GetToolHistory

---

# 76. Tool Registration Events

Baseline events include:

* ToolDiscovered
* ToolInspectionStarted
* ToolValidated
* ToolValidationFailed
* ToolAwaitingTrust
* ToolTrustDecisionRecorded
* ToolRegistered
* ToolInitializationStarted
* ToolBecameAvailable
* ToolBecameDegraded
* ToolBecameUnavailable
* ToolStopping
* ToolStopped
* ToolBlocked
* ToolUnblocked
* ToolMarkedInvalid
* ToolFailed
* ToolRemoved
* ToolCapabilityRegistered
* ToolCapabilityDisabled
* ToolHealthObserved
* ToolCompatibilityChanged
* ToolWorkerAssociated
* ToolWorkerDisassociated

---

# 77. Tool Invocation Aggregate

## 77.1 Aggregate Root

`ToolInvocation`

## 77.2 Aggregate Members

The Tool Invocation Aggregate may contain:

* Invocation Input Snapshot
* Permission Observation
* Approval Observation
* Dispatch Record
* Tool Process Reference
* Worker Operation Reference
* Progress Record
* Cancellation Record
* Timeout Record
* Candidate Tool Result
* Tool Failure
* External-State Observation
* Tool Result
* Invocation Transition

## 77.3 Aggregate Boundary

The Tool Invocation Aggregate owns:

* Tool Invocation identity
* Execution and Attempt references
* Tool identity observation
* capability
* current invocation state
* input snapshot
* dispatch identity
* progress observations
* cancellation state
* timeout state
* candidate result
* normalized failure
* external-state classification
* final normalized result
* invocation version
* transition history

It does not own:

* Execution state
* Tool Registration state
* worker lifecycle
* external-system state
* artifact content
* repository state
* process state
* approval state

---

# 78. Tool Invocation Responsibilities

The Tool Invocation Aggregate is responsible for:

1. Binding one invocation to one Execution Attempt.
2. Preserving Tool identity and version.
3. Preserving capability and version.
4. Preserving immutable input snapshot.
5. Preserving dispatch identity.
6. Tracking invocation lifecycle.
7. Recording progress.
8. Recording timeout.
9. Recording cancellation.
10. Normalizing Tool output.
11. Normalizing Tool errors.
12. Preserving external operation references.
13. Preserving unknown external state.
14. Recording artifacts by reference.
15. Enforcing optimistic concurrency.
16. Handling duplicate results.
17. Handling late results.
18. Producing Tool Invocation Events.
19. Preserving transition history.
20. Preventing direct Domain mutation.

---

# 79. Tool Invocation Identity

Every Tool Invocation has:

* Tool Invocation ID
* Execution ID
* Execution Attempt ID
* Tool ID
* Tool Instance ID
* Tool version
* Capability ID
* capability version
* Worker ID where applicable
* dispatch idempotency key

Tool Invocation ID remains stable across result collection and verification.

---

# 80. Tool Invocation State

The baseline Tool Invocation states are:

| State                   | Meaning                                                |
| ----------------------- | ------------------------------------------------------ |
| `Created`               | Invocation identity exists                             |
| `Validating`            | Input, permission, and compatibility are being checked |
| `Ready`                 | Invocation is eligible for dispatch                    |
| `Dispatching`           | Invocation request is being sent or process started    |
| `Running`               | Tool operation is active                               |
| `AwaitingResult`        | Operation may be complete but result is pending        |
| `AwaitingNormalization` | Raw output is being normalized                         |
| `Cancelling`            | Cancellation is in progress                            |
| `Cancelled`             | Invocation ended by cancellation                       |
| `TimedOut`              | Invocation exceeded its deadline                       |
| `Failed`                | Invocation ended unsuccessfully                        |
| `Succeeded`             | Invocation produced a normalized candidate result      |
| `Unknown`               | External outcome cannot be determined                  |
| `Superseded`            | Invocation is obsolete because newer work replaced it  |
| `Archived`              | Terminal invocation is removed from active views       |

---

# 81. Tool Invocation Lifecycle

```text id="tool005"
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
   +--> AwaitingNormalization
   +--> Succeeded
   +--> TimedOut
   +--> Unknown
   +--> Cancelling
   +--> Failed

AwaitingResult
   |
   +--> AwaitingNormalization
   +--> Unknown
   +--> TimedOut
   +--> Failed

AwaitingNormalization
   |
   +--> Succeeded
   +--> Failed
   +--> Unknown

Cancelling
   |
   +--> Cancelled
   +--> Unknown
   +--> Failed
```

---

# 82. Created Invocation

A `Created` invocation:

* has identity
* references one Execution Attempt
* references one Tool registration observation
* contains proposed normalized input
* has not dispatched

---

# 83. Validating Invocation

Validation checks:

* Tool availability observation
* capability match
* input schema
* permission
* approval
* path scope
* network scope
* worker authorization
* timeout
* idempotency
* classification
* configuration readiness

No external operation begins during Domain validation.

---

# 84. Ready Invocation

A `Ready` invocation:

* passed validation
* has immutable input snapshot
* has dispatch idempotency key
* has no external operation reference yet
* may be dispatched

---

# 85. Dispatching Invocation

Dispatching may:

* start local process
* send worker request
* send MCP request
* invoke desktop adapter
* open local IPC channel

Dispatching is a high-risk partial-failure boundary.

---

# 86. Running Invocation

A `Running` invocation has an active Tool operation.

It may expose:

* process ID
* worker operation ID
* MCP request ID
* application session ID
* progress
* heartbeat
* partial artifacts

---

# 87. AwaitingResult Invocation

The external operation may have completed, but Agent09 is waiting for:

* result payload
* process output
* remote response
* artifact registration
* final status
* output stream completion

Success is not assumed.

---

# 88. AwaitingNormalization Invocation

Raw output exists but requires conversion into a provider-neutral Tool Result.

Normalization may parse:

* exit code
* standard output
* JSON
* MCP response
* external API response
* application automation response
* artifact metadata

---

# 89. Cancelling Invocation

Cancellation may:

* send cancellation token
* terminate child process
* send remote cancellation
* request desktop operation stop
* wait for safe completion
* classify unknown state

Cancellation does not imply rollback.

---

# 90. Cancelled Invocation

A cancelled invocation:

* has no accepted successful result
* preserves partial evidence
* preserves external references
* records cancellation support and outcome
* is terminal

---

# 91. TimedOut Invocation

A timed-out invocation:

* exceeded a defined deadline
* may still be running externally
* may require cancellation
* may require external-state verification
* may later produce a late result

TimedOut does not automatically mean safe retry.

---

# 92. Failed Invocation

A failed invocation contains a normalized Tool Failure.

Possible causes:

* invalid input
* unauthorized operation
* Tool unavailable
* worker unavailable
* dispatch failure
* process failure
* network failure
* invalid output
* artifact failure
* policy rejection
* external confirmed failure

---

# 93. Succeeded Invocation

A succeeded invocation produced a normalized candidate Tool Result.

Execution still decides whether to accept the result.

Tool Invocation success does not directly complete:

* Execution
* Workflow Step
* Workflow
* Task

---

# 94. Unknown Invocation

An invocation becomes `Unknown` when external outcome cannot be determined.

It preserves:

* external operation identity
* dispatch identity
* target
* side-effect class
* idempotency
* last observation
* recovery guidance

---

# 95. Superseded Invocation

An invocation becomes superseded when:

* newer Attempt replaces it
* Workflow is superseded
* result is no longer applicable
* operation remains historical

Superseded does not erase external side effects.

---

# 96. Invocation Input Snapshot

The input snapshot contains normalized, immutable invocation data.

Potential fields:

* capability
* target
* repository
* branch
* working directory
* path
* artifact references
* arguments
* timeout
* cancellation support expectation
* idempotency
* approval reference
* authorization scope
* classification
* expected outputs

---

# 97. Invocation Input Rules

* snapshot is immutable after dispatch.
* secret values are not persisted.
* paths are canonicalized.
* provider SDK types are excluded.
* classification is preserved.
* target scope is explicit.
* input hash may be recorded.
* materially changed input requires a new invocation.

---

# 98. Dispatch Record

A Dispatch Record may contain:

* Dispatch ID
* Tool Invocation ID
* idempotency key
* Tool ID
* Tool version
* worker
* host
* endpoint
* process reference
* dispatch timestamp
* protocol version
* result

---

# 99. Dispatch Rules

1. dispatch requires valid invocation state.
2. dispatch requires authorization.
3. dispatch requires valid approval where applicable.
4. dispatch key is unique.
5. duplicate dispatch is reconciled.
6. cancellation is checked immediately before dispatch.
7. external operation reference is stored as early as practical.
8. partial dispatch failure is recoverable.
9. Tool cannot expand target scope.
10. dispatch is auditable when privileged.

---

# 100. Tool Invocation Progress

Progress may contain:

* phase
* percentage
* message
* current target
* processed count
* total count
* artifact reference
* heartbeat
* timestamp

Progress is observational and may be stale.

---

# 101. Progress Rules

* progress is bounded.
* secret values are prohibited.
* full sensitive output is not embedded.
* duplicate progress is tolerated.
* out-of-order progress is identified.
* progress does not establish success.
* progress belongs to one invocation.

---

# 102. Tool Invocation Timeout

Timeout policy may define:

* dispatch timeout
* execution timeout
* result timeout
* cancellation timeout
* normalization timeout

A timeout record includes:

* type
* deadline
* observed timestamp
* external operation reference
* cancellation request
* state classification

---

# 103. Tool Invocation Cancellation

Cancellation support may be:

* Immediate
* Cooperative
* BestEffort
* Unsupported

Cancellation outcome may be:

* CancelledBeforeDispatch
* CancellationAccepted
* CancellationConfirmed
* CancellationUnsupported
* CancellationTimedOut
* ExternalStateUnknown
* AlreadyCompleted

---

# 104. Tool Result

A normalized Tool Result may include:

* Tool Invocation ID
* Tool ID
* capability
* status
* summary
* structured output
* artifact references
* external references
* warnings
* metrics
* external-state classification
* verification requirements
* completion timestamp

---

# 105. Tool Result Rules

* Tool result is untrusted.
* result is immutable.
* result belongs to one invocation.
* result schema is versioned.
* secret values are prohibited.
* large content is referenced.
* provider-specific types are excluded.
* result may require Execution-level verification.
* success does not imply Task completion.

---

# 106. Tool Failure

A normalized Tool Failure may include:

* failure category
* summary
* detail reference
* retryability observation
* external-state classification
* Tool-specific code
* exit code
* worker code
* artifact references
* occurred timestamp

Tool-specific details remain supplemental.

---

# 107. Tool Failure Categories

Baseline categories include:

* InvalidInput
* Unauthorized
* ApprovalRequired
* PolicyRejected
* ToolUnavailable
* ToolDegraded
* WorkerUnavailable
* DependencyUnavailable
* DispatchFailure
* ProcessFailure
* NetworkFailure
* Timeout
* CancellationFailure
* ResourceExhausted
* Conflict
* InvalidOutput
* MissingArtifact
* IntegrityFailure
* ExternalConfirmedFailure
* ExternalStateUnknown
* TransientFailure
* PermanentFailure
* Unknown

---

# 108. Failure Normalization Rules

* provider-specific errors are mapped.
* raw stack traces are not exposed by default.
* credentials are redacted.
* timeout remains distinct.
* cancellation remains distinct.
* authorization failure is not transient.
* approval requirement is not Tool malfunction.
* unknown external state remains explicit.
* normalized category is stable.

---

# 109. External-State Classification

A Tool Invocation may classify external state as:

* NotApplicable
* NotStarted
* InProgress
* ConfirmedSucceeded
* ConfirmedFailed
* Inconsistent
* Unknown

The Tool reports observations.

Execution or verification policy determines accepted meaning.

---

# 110. External Operation Reference

Possible external references:

* process ID
* Git commit hash
* Git remote operation
* worker operation ID
* MCP request ID
* provider request ID
* file path and hash
* application document ID
* Build System operation ID
* external ticket ID

These references support verification and recovery.

---

# 111. Unknown External State Rules

1. unknown is not success.
2. unknown is not confirmed failure.
3. external operation identity is preserved.
4. side-effect class is preserved.
5. idempotency is preserved.
6. retry is blocked when unsafe.
7. authoritative verification is requested.
8. late result is reconciled.
9. Human review may be required.
10. resolution is explicit.

---

# 112. Tool Invocation Commands

Baseline commands include:

* CreateToolInvocation
* ValidateToolInvocation
* MarkToolInvocationReady
* DispatchToolInvocation
* AttachExternalOperation
* RecordToolInvocationStarted
* RecordToolInvocationProgress
* MarkToolInvocationAwaitingResult
* RecordRawToolOutput
* NormalizeToolOutput
* RecordToolResult
* RecordToolFailure
* RecordToolTimeout
* RequestToolInvocationCancellation
* CompleteToolInvocationCancellation
* MarkToolInvocationUnknown
* SupersedeToolInvocation
* ArchiveToolInvocation

---

# 113. CreateToolInvocation Command

Required inputs:

* Execution ID
* Attempt ID
* Tool resolution observation
* capability
* normalized input
* timeout
* idempotency
* authorization scope
* approval reference where applicable
* correlation
* dispatch idempotency key

Result:

* invocation created in `Created`
* ToolInvocationCreated Event

---

# 114. ValidateToolInvocation Command

Validation includes:

* Tool registration state
* capability match
* input schema
* authorization
* approval
* project scope
* repository scope
* path scope
* network scope
* worker trust
* timeout
* classification

Result:

* Ready
* Failed
* ApprovalRequired
* Unauthorized
* ToolUnavailable

---

# 115. DispatchToolInvocation Command

Preconditions:

* invocation is `Ready`
* Tool is available
* authorization valid
* approval valid
* cancellation absent
* dispatch key valid
* expected version matches

Result:

* invocation becomes `Dispatching`
* external operation starts through adapter
* dispatch result is recorded

---

# 116. AttachExternalOperation Command

Inputs:

* external operation type
* external operation ID
* process or worker reference
* start timestamp
* endpoint where safe
* protocol version

The reference is stored before or immediately after external dispatch where practical.

---

# 117. RecordToolInvocationProgress Command

Rules:

* invocation is active.
* progress belongs to current invocation.
* stale progress may be ignored.
* secret values are excluded.
* progress does not alter terminal outcome.
* duplicate progress is tolerated.

---

# 118. RecordRawToolOutput Command

Raw output is stored only when policy permits.

Preferred handling:

* parse immediately
* store large output as Artifact
* redact secrets
* preserve hash
* preserve source
* preserve classification

Raw output does not become normalized Tool Result automatically.

---

# 119. NormalizeToolOutput Command

Normalization validates:

* output format
* output version
* required fields
* status
* artifacts
* external references
* failure details
* classification
* secret redaction

Result:

* normalized candidate Tool Result
* normalized Tool Failure
* invalid output failure
* unknown state

---

# 120. RecordToolResult Command

Preconditions:

* invocation is active or awaiting normalization
* result belongs to invocation
* duplicate handling passes
* output schema valid
* expected version matches

Result:

* invocation becomes `Succeeded`
* ToolInvocationSucceeded Event

---

# 121. RecordToolFailure Command

Preconditions:

* failure evidence exists
* invocation is nonterminal
* failure normalized
* expected version matches

Result:

* invocation becomes `Failed`
* ToolInvocationFailed Event

---

# 122. RecordToolTimeout Command

Preconditions:

* deadline passed
* invocation active
* timeout not already recorded

Result:

* invocation becomes `TimedOut` or `Unknown`
* cancellation may be requested
* ToolInvocationTimedOut Event

---

# 123. RequestToolInvocationCancellation Command

Preconditions:

* invocation nonterminal
* actor or cause authorized
* expected version matches

Result:

* invocation becomes `Cancelling`
* cancellation request sent through adapter
* ToolInvocationCancellationRequested Event

---

# 124. MarkToolInvocationUnknown Command

Preconditions:

* external outcome cannot be determined
* evidence exists
* external operation reference exists where available

Result:

* invocation becomes `Unknown`
* retry safety information preserved
* ToolInvocationStateBecameUnknown Event

---

# 125. Tool Invocation Queries

Baseline queries include:

* GetToolInvocation
* GetToolInvocationState
* GetToolInvocationHistory
* GetToolInvocationProgress
* GetToolInvocationInput
* GetToolInvocationResult
* GetToolInvocationFailure
* GetToolInvocationExternalState
* GetToolInvocationsByExecution
* GetToolInvocationsByTool
* GetActiveToolInvocations
* GetUnknownToolInvocations
* GetTimedOutToolInvocations
* GetToolInvocationsByWorker

---

# 126. Tool Invocation Events

Baseline events include:

* ToolInvocationCreated
* ToolInvocationValidated
* ToolInvocationValidationFailed
* ToolInvocationMarkedReady
* ToolInvocationDispatchStarted
* ToolInvocationExternalOperationAttached
* ToolInvocationStarted
* ToolInvocationProgressed
* ToolInvocationAwaitingResult
* ToolInvocationOutputReceived
* ToolInvocationNormalizationStarted
* ToolInvocationSucceeded
* ToolInvocationFailed
* ToolInvocationTimedOut
* ToolInvocationCancellationRequested
* ToolInvocationCancelled
* ToolInvocationStateBecameUnknown
* ToolInvocationSuperseded
* ToolInvocationArchived

---

# 127. Tool Event Envelope

Each Tool Event includes:

* Event ID
* Event type
* Event version
* Tool ID
* Tool version
* Tool Instance ID
* Tool Invocation ID where applicable
* Execution ID where applicable
* Attempt ID where applicable
* capability
* occurred timestamp
* actor or component identity
* correlation ID
* causation ID
* classification
* payload

Secret values are prohibited.

---

# 128. Tool Registration Version

The Tool Registration Aggregate uses optimistic concurrency.

Version increments for:

* lifecycle transition
* trust observation
* health observation accepted as current state
* capability registration
* capability disablement
* compatibility change
* worker association
* configuration reference change
* removal

---

# 129. Tool Invocation Version

The Tool Invocation Aggregate uses optimistic concurrency.

Version increments for:

* invocation state transition
* external operation attachment
* progress record where authoritative storage requires
* timeout
* cancellation
* raw output registration
* result normalization
* terminal result
* unknown-state observation

---

# 130. Tool Concurrency

Concurrency concerns include:

* duplicate Tool registration
* simultaneous health updates
* Tool removed during resolution
* Tool blocked during invocation
* duplicate dispatch
* cancellation during dispatch
* timeout and success race
* worker disconnect during result
* late result after retry
* two invocations writing same workspace
* two desktop invocations controlling one application

---

# 131. Tool Concurrency Controls

Controls include:

* optimistic concurrency
* Tool identity uniqueness
* Tool Instance uniqueness
* dispatch idempotency key
* one terminal result
* duplicate result detection
* Tool capacity limits
* worker capacity limits
* repository locks
* desktop-session locks
* application locks
* path-level locks
* leases
* outbox
* inbox deduplication

---

# 132. Tool Capacity

A Tool may declare capacity:

* maximum concurrent invocation
* per-capability capacity
* per-project capacity
* per-worker capacity
* exclusive mode
* resource-weighted capacity

Capacity is operational metadata.

It does not change Domain capability semantics.

---

# 133. Exclusive Tool

Some Tools require exclusive access.

Examples:

* PowerPoint desktop session
* Visual Studio interactive instance
* one repository write workspace
* one shared hardware device

Exclusive access may use a lease.

Lease loss does not prove external operation stopped.

---

# 134. Tool Invocation Lease

A lease may include:

* Tool ID
* Tool Instance ID
* resource key
* holder
* Tool Invocation ID
* acquired timestamp
* expiration
* renewal timestamp

Only the valid holder may dispatch under the leased resource.

---

# 135. Duplicate Dispatch

Duplicate dispatch may occur after:

* timeout
* Host restart
* worker response loss
* Event redelivery

Rules:

* use dispatch idempotency key.
* locate existing invocation where possible.
* do not create a second non-idempotent operation blindly.
* preserve both observations if conflict occurs.
* enter recovery when uncertain.

---

# 136. Late Tool Result

A late result may arrive after:

* timeout
* cancellation
* supersession
* worker recovery
* replacement Attempt

Possible decisions:

* preserve as evidence
* accept if still valid
* reject as stale
* mark conflict
* trigger external-state verification
* request Human review

The Tool Invocation does not directly change Execution acceptance.

---

# 137. Tool Persistence

Tool Registration persistence preserves:

* identity
* version
* capabilities
* permissions
* trust
* lifecycle
* health
* compatibility
* worker association
* history

Tool Invocation persistence preserves:

* identity
* Execution and Attempt references
* Tool observation
* input snapshot
* dispatch record
* progress
* timeout
* cancellation
* result
* failure
* external state
* version
* transition history

---

# 138. Tool Repository Ports

Application may depend on logical ports such as:

* Tool Registration Repository
* Tool Invocation Repository
* Capability Catalog
* Tool Health Repository
* Tool Lease Store
* Tool Resolution Service

Exact interfaces belong to later Specifications.

---

# 139. Tool Host Boundary

The Tool Host coordinates:

* discovery
* validation
* registration
* initialization
* health
* capability resolution
* invocation dispatch
* cancellation
* result normalization
* isolation
* worker communication

The Tool Host does not own:

* Task state
* Workflow state
* Execution acceptance
* Human approval
* Knowledge authority

---

# 140. Tool Adapter Boundary

A Tool adapter translates between:

* normalized capability contracts
* external SDK or protocol
* normalized Tool Result
* normalized Tool Failure

External SDK types remain inside the adapter.

---

# 141. Process Tool Security

A process Tool request should define:

* executable
* structured argument list
* working directory
* environment allowlist
* timeout
* cancellation
* output limits
* resource limits
* network policy
* filesystem scope
* identity

Shell string concatenation is avoided.

---

# 142. Filesystem Tool Security

Filesystem Tool rules include:

* approved root
* canonical path
* traversal prevention
* symlink escape prevention
* overwrite policy
* atomic write where practical
* content validation
* post-write verification
* deletion approval
* classification inheritance

---

# 143. Git Tool Security

Git Tool capabilities may include:

* status
* log
* diff
* stage
* commit
* push
* fetch
* branch inspect

Rules:

* repository scope is explicit.
* credentials are not returned.
* hooks are treated as executable code.
* protected branch write requires approval.
* commit success requires commit hash.
* push success requires remote verification.
* force operations require heightened controls.

---

# 144. Build Tool Security

Build Tool controls may include:

* isolated workspace
* controlled SDK
* package source control
* restricted network
* resource limits
* timeout
* artifact verification
* no unnecessary secrets
* process-tree tracking

Build scripts are untrusted executable content.

---

# 145. Visual Studio Tool Security

Controls include:

* dedicated profile
* approved extensions
* scoped solution
* interactive session
* modal-dialog handling
* no unsafe forced termination
* unsaved Human work protection
* application version tracking

---

# 146. PowerPoint Tool Security

Controls include:

* approved file path
* macro policy
* protected-view handling
* overwrite approval
* external-link policy
* desktop-session isolation
* uncertain save-state handling
* application cleanup

---

# 147. Screenshot Tool Security

Controls include:

* capture target
* window or region preference
* minimal scope
* classification
* artifact hash
* retention
* redaction
* unrelated-window protection

---

# 148. Image Compare Tool Security

Controls include:

* file-type validation
* image-size limit
* parser isolation
* memory limit
* timeout
* difference-artifact classification
* deterministic threshold policy

---

# 149. MCP Tool Security

Controls include:

* endpoint authentication
* endpoint trust
* descriptor validation
* schema validation
* project scope
* capability mapping
* permission mapping
* timeout
* cancellation
* result normalization
* rate limit
* audit

---

# 150. Remote Worker Security

Controls include:

* worker authentication
* worker authorization
* secure transport
* protocol version
* Tool inventory
* package hash
* project scope
* repository scope
* artifact integrity
* replay protection
* operation ID
* heartbeat
* unknown-state recovery

---

# 151. Tool Secret Handling

A Tool may request a secret reference for a defined purpose.

Rules:

* secret value is not stored in Tool Registration.
* secret value is not stored in Tool Invocation.
* secret value is not logged.
* secret value is not returned.
* Tool receives only required secret.
* secret purpose is scoped.
* secret access may be audited.
* extension cannot enumerate unrelated secrets.

---

# 152. Tool Network Access

Network access is scoped by:

* destination
* port
* protocol
* purpose
* capability
* project
* classification
* proxy
* certificate policy

Arbitrary outbound access is denied by default.

---

# 153. Tool Artifact Handling

Tools may consume or produce Artifact references.

Rules:

* artifact identity is preserved.
* artifact content hash is recorded where practical.
* classification is preserved.
* large output is stored as Artifact.
* executable artifact is not trusted automatically.
* missing required artifact invalidates success.
* Tool does not own artifact retention policy.

---

# 154. Tool Audit

Audit-worthy actions include:

* Tool installation
* trust decision
* Tool block or unblock
* permission increase
* protected branch invocation
* destructive invocation
* secret-scoped invocation
* remote worker invocation
* desktop automation
* external disclosure
* manual result override
* unknown-state resolution
* Tool removal

---

# 155. Tool Privacy

Tool records should avoid embedding:

* full source files
* screenshots
* passwords
* access tokens
* private keys
* full process environment
* full sensitive command output
* personal desktop content

Sensitive output is redacted or stored as classified Artifact.

---

# 156. Tool Retention

Retention may include:

* Tool registration history
* trust history
* capability history
* health history
* invocation history
* result references
* failures
* external references
* audit references

Exact retention belongs to policy.

---

# 157. Tool Deletion

Hard deletion is exceptional.

Preferred alternatives:

* removal
* archival
* tombstone
* restricted access

Historical invocation identity must remain understandable.

---

# 158. Tool Validation Policy

A Tool Validation Policy evaluates:

* descriptor
* identity
* version
* capability contracts
* package integrity
* trust requirement
* compatibility
* permissions
* dependencies
* platform
* configuration

---

# 159. Tool Availability Policy

A Tool Availability Policy evaluates:

* lifecycle
* health
* trust
* compatibility
* worker
* configuration
* capability state
* security policy

It returns:

* Available
* Degraded
* Unavailable
* Blocked
* Invalid

---

# 160. Capability Resolution Policy

A Capability Resolution Policy evaluates:

* capability compatibility
* trust
* health
* authorization
* approval
* platform
* Local First preference
* cost
* latency
* resource availability

It returns a decision and rationale.

---

# 161. Tool Invocation Validation Policy

This policy evaluates:

* Tool availability
* capability match
* input
* permission
* approval
* project
* target scope
* path
* network
* worker
* timeout
* idempotency
* classification

---

# 162. Tool Result Normalization Policy

This policy evaluates:

* raw output format
* output schema
* exit status
* required fields
* artifacts
* external references
* failure mapping
* secret redaction
* classification

---

# 163. Tool Cancellation Policy

This policy evaluates:

* current invocation state
* cancellation support
* side-effect class
* external operation state
* timeout
* force permission
* cleanup requirement

---

# 164. Tool Failure Policy

This policy maps Tool-specific failures to normalized failure categories and retry observations.

It must preserve:

* timeout distinction
* cancellation distinction
* unknown-state distinction
* authorization distinction
* approval distinction

---

# 165. Domain Service Boundaries

Tool Domain Services may depend on:

* Tool Registration entities
* Tool Invocation entities
* capability descriptors
* trust observations
* health observations
* policy inputs
* abstract time

They do not depend directly on:

* database SDK
* concrete process runner
* Git SDK
* MCP SDK
* PowerPoint COM
* Visual Studio API
* HTTP client
* UI

---

# 166. Tool Error Model

Tool-specific Domain errors may include:

* ToolNotFound
* ToolRegistrationConflict
* ToolVersionConflict
* ToolInvalid
* ToolBlocked
* ToolUnavailable
* ToolDegradedNotAllowed
* ToolTrustInsufficient
* ToolCompatibilityFailure
* CapabilityNotFound
* CapabilityVersionMismatch
* CapabilityAmbiguous
* ToolPermissionDenied
* ToolApprovalRequired
* ToolWorkerUnavailable
* ToolWorkerUntrusted
* ToolInvocationNotFound
* ToolInvocationVersionConflict
* ToolInvocationAlreadyTerminal
* ToolInvocationInvalidState
* ToolInvocationDispatchConflict
* ToolInvocationTimeout
* ToolInvocationCancellationFailed
* ToolInvocationResultInvalid
* ToolInvocationExternalStateUnknown

Exact error contracts belong to API Specifications.

---

# 167. Tool Registration Invariants

1. Tool ID is stable.
2. Tool version is explicit.
3. capability version is explicit.
4. permission declaration is explicit.
5. declaration does not grant permission.
6. discovery does not imply registration.
7. registration does not imply availability.
8. blocked Tool cannot initialize.
9. invalid Tool cannot become available.
10. unavailable Tool cannot resolve normally.
11. trust is explicit.
12. compatibility is explicit.
13. health freshness is explicit.
14. untrusted Tool does not run in-process.
15. removed Tool remains historically identifiable.
16. capability changes are versioned.
17. lifecycle history is immutable.
18. stale mutation is rejected.
19. extension identity is preserved.
20. Human authority remains final.

---

# 168. Tool Invocation Invariants

1. Tool Invocation belongs to one Execution Attempt.
2. Tool Invocation ID is stable.
3. Tool identity observation is preserved.
4. capability requirement is preserved.
5. input snapshot is immutable after dispatch.
6. dispatch idempotency key is unique.
7. one invocation has at most one terminal normalized result.
8. Tool output is untrusted.
9. secret values are prohibited.
10. provider-specific types are normalized.
11. timeout is distinct from failure.
12. cancellation is distinct from failure.
13. unknown state is explicit.
14. non-idempotent unknown operation is not retried blindly.
15. late result is reconciled.
16. duplicate result does not overwrite state.
17. Tool does not mutate Execution state directly.
18. Tool does not mutate Workflow state directly.
19. Tool does not invoke another Tool directly.
20. transition history is immutable.

---

# 169. Capability Invariants

1. Capability is provider-neutral.
2. Capability ID is stable.
3. Capability version is explicit.
4. input contract is explicit.
5. output contract is explicit.
6. side-effect class is explicit.
7. idempotency is explicit.
8. permission requirements are explicit.
9. cancellation support is explicit.
10. timeout support is explicit.
11. capability does not grant authorization.
12. Tool substitution preserves semantics.
13. breaking changes require new major version.
14. active invocation preserves capability version.
15. concrete SDK types remain outside capability contracts.

---

# 170. Remote Worker Invariants

1. Worker identity is explicit.
2. Worker authentication is required.
3. Worker authorization is scoped.
4. worker trust is distinct from Tool trust.
5. worker capability inventory is versioned.
6. remote operation ID is preserved.
7. secure transport is required.
8. replay protection is applied where relevant.
9. disconnect does not imply failure.
10. unknown remote state is explicit.
11. artifact integrity is verified.
12. project scope is enforced.

---

# 171. Example: Git Status Tool

```text id="tool006"
Capability Requirement
    repository.inspect
        |
        v
Resolve Git Tool
        |
        v
Create Tool Invocation
        |
        v
Validate Repository Scope
        |
        v
Run Git Status
        |
        v
Normalize Output
        |
        v
Tool Invocation Succeeded
```

The result remains untrusted until Execution validation.

---

# 172. Example: Git Commit Tool

```text id="tool007"
Capability
    repository.commit
        |
        v
Validate Repository Write Permission
        |
        v
Validate Approval if Required
        |
        v
Create Commit
        |
        v
Capture Commit Hash
        |
        v
Verify Commit
        |
        v
Normalized Tool Result
```

Commit creation is non-idempotent.

---

# 173. Example: Git Push Unknown State

```text id="tool008"
Push Invocation Running
    |
    v
Network Connection Lost
    |
    v
Tool Invocation Unknown
    |
    v
Preserve Remote and Commit References
    |
    v
Execution Requests Remote Verification
```

The Tool does not blindly push again.

---

# 174. Example: Build Tool

```text id="tool009"
Build Capability
    |
    v
Resolve Build Tool
    |
    v
Validate SDK and Workspace
    |
    v
Run Build Process
    |
    v
Collect Exit Code and Artifacts
    |
    v
Normalize Result
```

Build success still requires expected artifacts where policy demands.

---

# 175. Example: PowerPoint Tool

```text id="tool010"
presentation.open
    |
    v
Resolve Windows Worker
    |
    v
Validate Desktop Session
    |
    v
Open Presentation
    |
    v
Return Application Session Reference
```

The PowerPoint Tool does not invoke the Screenshot Tool directly.

---

# 176. Example: Screenshot Tool

```text id="tool011"
screen.capture
    |
    v
Validate Capture Target
    |
    v
Capture Window or Region
    |
    v
Store Classified Artifact
    |
    v
Return Artifact Reference
```

---

# 177. Example: Image Compare Tool

```text id="tool012"
image.compare
    |
    v
Validate Input Images
    |
    v
Run Comparison
    |
    v
Produce Difference Metrics
    |
    v
Optionally Produce Difference Artifact
    |
    v
Normalize Result
```

---

# 178. Example: MCP Tool

```text id="tool013"
Capability Requirement
    |
    v
Resolve MCP-backed Tool
    |
    v
Validate Endpoint Trust and Schema
    |
    v
Dispatch MCP Request
    |
    v
Validate MCP Response
    |
    v
Normalize Tool Result
```

---

# 179. Example: Worker Disconnect

```text id="tool014"
Remote Tool Invocation Running
    |
    v
Worker Disconnects
    |
    v
Heartbeat Becomes Stale
    |
    v
Tool Invocation Unknown
    |
    v
Query Worker Operation ID
    |
    +--> Running
    +--> Completed
    +--> Failed
    +--> Missing
    +--> Unknown
```

---

# 180. Example: Tool Degradation

```text id="tool015"
Tool Available
    |
    v
Screenshot Capability Fails Health Check
    |
    v
Tool Degraded
    |
    +--> PowerPoint Open Remains Available
    |
    +--> Screenshot Capability Removed from Resolution
```

---

# 181. Example: Tool Blocking

```text id="tool016"
Tool Available
    |
    v
Package Integrity Violation Detected
    |
    v
Tool Blocked
    |
    v
New Invocation Denied
    |
    v
Active Invocation Reviewed
```

---

# 182. Domain Test Scenarios

Required Tool tests should cover:

* discover Tool
* inspect metadata
* validate Tool
* reject invalid descriptor
* require trust
* record trust decision
* register Tool
* initialize Tool
* mark available
* mark degraded
* mark unavailable
* block Tool
* remove Tool
* register capability
* reject duplicate conflicting capability
* evaluate compatibility
* record health
* create Tool Invocation
* reject unavailable Tool invocation
* validate capability match
* validate permission
* validate approval
* dispatch invocation
* attach external operation
* record progress
* record result
* normalize failure
* timeout invocation
* cancel invocation
* handle unsupported cancellation
* mark unknown
* handle duplicate result
* reconcile late result
* recover worker disconnect
* archive invocation
* reject stale version

---

# 183. Architecture Tests

Architecture tests should verify:

* Tool contracts do not reference concrete external SDK types.
* Tool does not mutate Workflow state.
* Tool does not mutate Execution state.
* Tool does not invoke another Tool directly.
* Tool Registration is separate from Tool Invocation.
* permission declaration is separate from authorization.
* untrusted Tool cannot run in-process.
* Tool output is normalized.
* secret values do not appear in Domain contracts.
* capability is provider-neutral.

---

# 184. Persistence Tests

Persistence tests should verify:

* Tool Registration round trip
* capability preservation
* trust history
* lifecycle history
* health history
* worker association
* Tool Invocation round trip
* input snapshot
* dispatch record
* progress
* timeout
* cancellation
* result
* failure
* unknown state
* version conflict
* transition history
* outbox atomicity

---

# 185. Security Tests

Security tests should verify:

* untrusted Tool blocked from in-process execution
* unauthorized capability denied
* protected branch operation requires approval
* path traversal rejected
* symlink escape rejected
* unauthorized network destination denied
* secret values redacted
* remote worker authentication required
* revoked trust removes Tool from resolution
* package-integrity failure blocks Tool
* Tool cannot broaden target scope
* destructive operation audited

---

# 186. Recovery Tests

Recovery tests should verify:

* Host restart during dispatch
* Host restart during running invocation
* missing external operation reference
* duplicate dispatch
* process crash
* worker disconnect
* MCP timeout
* PowerPoint save uncertainty
* Git push unknown state
* cancellation timeout
* late result
* Tool removal with historical invocation
* health recovery
* worker reassociation

---

# 187. Migration Considerations

Tool schema evolution must preserve:

* Tool ID
* Tool Instance ID
* Tool version
* capability versions
* trust history
* lifecycle history
* permission declarations
* health history
* worker association
* Tool Invocation IDs
* Execution references
* input snapshots
* dispatch references
* results
* failures
* external-state history
* transition history

Historical capability semantics must not be silently reinterpreted.

---

# 188. Compatibility Considerations

Compatibility applies to:

* Tool lifecycle states
* Tool health states
* trust levels
* capability contracts
* side-effect classifications
* idempotency classifications
* permission declarations
* Tool Event schemas
* Tool Invocation states
* normalized result formats
* failure categories
* worker protocol observations

Changed semantic meaning is a breaking change.

---

# 189. Initial Implementation Baseline

The initial implementation should provide:

* Tool Registration Aggregate
* Tool Invocation Aggregate
* Tool ID
* Tool Instance ID
* Tool version
* capability descriptors
* capability versions
* permission declarations
* lifecycle state
* trust state
* health state
* compatibility
* worker association
* capability resolution observations
* invocation input snapshot
* dispatch idempotency key
* progress
* timeout
* cancellation
* normalized result
* normalized failure
* unknown external state
* optimistic concurrency
* transition history
* Domain Events
* repository ports
* Domain tests

Initial Tools should include:

* Git Tool
* Build Tool
* Filesystem Tool
* Image Compare Tool
* optional Visual Studio Tool
* optional PowerPoint Tool
* optional Screenshot Tool
* optional MCP-backed Tool

---

# 190. Future Evolution

Future Tool capabilities may include:

* signed Tool packages
* managed Tool registry
* Tool certification
* remote attestation
* richer resource accounting
* deterministic sandbox profiles
* policy-generated permission profiles
* capability composition
* resumable invocations
* streamed artifacts
* Tool simulation
* Tool replay
* redundant Tool execution
* quorum verification
* organization-managed Tool catalogs

These additions must preserve capability neutrality, Tool isolation, and Human authority.

---

# 191. Out of Scope

This document does not select:

* plugin framework
* package registry
* package format
* manifest serialization
* process-runner library
* MCP SDK
* remote worker protocol
* message queue
* Event Bus
* database
* ORM
* health-check library
* sandbox runtime
* container platform
* code-signing provider
* exact retry limits
* exact timeout values
* exact Tool ID format

Those decisions belong to Specification, Development, Deployment, Security, or ADR documents.

---

# 192. Traceability

## 192.1 Derived From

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
* `docs/03-Domain/0330-ExecutionModel.md`

## 192.2 Referenced By

* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/`
* `docs/05-API/`
* `docs/06-Development/`
* `docs/07-ADR/`
* Tool Host implementation
* Tool extension contracts
* remote Worker implementation
* MCP integration
* capability catalog
* Tool persistence
* Tool tests
* security tests
* operations monitoring

---

# 193. References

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
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
