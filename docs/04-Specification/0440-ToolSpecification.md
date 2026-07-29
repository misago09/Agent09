# 0440-ToolSpecification.md

---

# Document Metadata

| Field                 | Value                                                                                                                                                                                                                                                                                                                                                                                        |
| --------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document              | Tool Specification                                                                                                                                                                                                                                                                                                                                                                           |
| Document ID           | SPEC-0440                                                                                                                                                                                                                                                                                                                                                                                     |
| Version               | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                         |
| Status                | Draft                                                                                                                                                                                                                                                                                                                                                                                         |
| Owner                 | Agent09 Specification Team                                                                                                                                                                                                                                                                                                                                                                    |
| Primary Domain Source | `docs/03-Domain/0340-ToolModel.md`                                                                                                                                                                                                                                                                                                                                                            |
| Depends On            | `AGENTS.md`, `docs/04-Specification/0400-SpecificationOverview.md`, `docs/04-Specification/0410-TaskSpecification.md`, `docs/04-Specification/0420-WorkflowSpecification.md`, `docs/04-Specification/0430-ExecutionSpecification.md`, Architecture documents `0210`-`0290`, Domain documents `0300`-`0370` |
| Contextual Source     | `Agent09_Custom_GPT_Handoff.md` |
| Last Updated          | 2026-07-30                                                                                                                                                                                                                                                                                                                                                                                    |

---

# 1. Purpose

This document defines implementation-ready behavioral contracts for the Agent09 Tool Domain.

It specifies:

* Tool Registration and Tool Invocation Aggregate behavior
* capability identity, contracts, versions, side effects, and idempotency
* discovery, inspection, validation, trust, registration, initialization, health, compatibility, and removal
* capability resolution, dispatch, progress, output normalization, timeout, cancellation, Unknown, and recovery
* local, remote-worker, process-isolated, desktop, and MCP-backed Tool behavior
* permissions, isolation, filesystem, repository, Git, Build, and desktop security boundaries
* Application Services, policies, Repositories, provider-neutral Ports, Events, queries, and read models
* optimistic concurrency, leases, capacity, persistence, outbox, inbox, audit, and observability
* acceptance, testing, compatibility, and migration requirements

This Specification translates `0340-ToolModel.md` into contracts that can be implemented without redefining Tool Domain meaning.

---

# 2. Scope

This document covers:

* one registered Tool instance and version per Tool Registration Aggregate
* one bounded external operation per Tool Invocation Aggregate
* Tool, Tool Instance, Registration, Invocation, Dispatch, Worker, and external-operation identities
* provider-neutral capability descriptors and resolution requirements
* Tool lifecycle, health, trust, compatibility, and logical availability
* invocation input snapshots, progress, raw-output references, normalized candidate results, failures, and external-state observations
* Tool Host coordination across local adapters, remote workers, MCP servers, processes, and desktop sessions
* restart, worker-loss, process-loss, response-loss, cancellation, timeout, and late-result reconciliation
* historical preservation, archival, retention, and removal

---

# 3. Non-Goals

This document does not define:

* concrete framework, plugin loader, SDK, package manager, sandbox, database, ORM, Event Bus, queue, or lease technology
* exact interface or class names
* exact manifest, package, API, wire, storage, or serialization schema
* exact MCP SDK or protocol binding
* exact process command, remote-worker transport, health-check protocol, or desktop automation API
* exact timeout, capacity, retry, lease, retention, or page-size values
* Workflow scheduling, Execution result acceptance, Task completion, or Knowledge promotion
* UI layout or deployment topology

Those concerns belong to API, Development, Deployment, Configuration, Security, or ADR documents.

---

# 4. Upstream Traceability

## 4.1 Primary Domain Source

* `docs/03-Domain/0340-ToolModel.md`

## 4.2 Related Domain Sources

* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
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

## 4.4 Specification Sources

* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/04-Specification/0420-WorkflowSpecification.md`
* `docs/04-Specification/0430-ExecutionSpecification.md`

---

# 5. Normative Language and Terminology

`MUST`, `MUST NOT`, `SHOULD`, `SHOULD NOT`, and `MAY` have the meanings defined by `0400-SpecificationOverview.md`.

Tool, Tool Registration, Tool Invocation, capability, candidate Tool Result, Tool Failure, external operation, Unknown, trust, health, compatibility, worker, lease, Event, Artifact, and Port preserve their Domain meanings. State names are code-formatted and case-sensitive semantic labels.

---

# 6. Tool Boundary

A Tool is a registered, versioned, permission-declaring implementation of one or more provider-neutral capabilities. It performs bounded external work and reports normalized observations.

The Tool Host is the only Agent09 boundary that registers and invokes Tools. Agents, models, Planner, Workflow, and Tool implementations MUST NOT invoke a Tool implementation directly.

A Tool and the Tool Host MUST NOT:

* mutate Execution, Workflow, Workflow Step, Task, Approval, Artifact, Memory, or Knowledge state
* accept, reject, validate as authoritative, or otherwise decide an Execution result
* accept an Execution result as command, Port, policy, or adapter input
* complete an Execution, Workflow Step, Workflow, or Task
* invoke another Tool directly
* infer approval or permission from an Event, model output, prior invocation, or availability
* treat a normalized Tool success as accepted engineering success

The Tool Domain MAY store Execution ID and Attempt ID as immutable correlation references. It produces a candidate Tool Result only. The Execution Application Service consumes that candidate through an authorized command and independently decides result acceptance under `0430-ExecutionSpecification.md`.

---

# 7. Aggregate Separation

The Tool Domain contains two authoritative Aggregate types:

| Aggregate | Owns | MUST NOT own |
| --------- | ---- | ------------ |
| Tool Registration | Tool identity, capabilities, permissions, lifecycle, trust, health, compatibility, worker associations, availability, version, history | Invocation state, Execution state, worker lifecycle, external process, secrets, project authorization |
| Tool Invocation | Invocation identity, Execution and Attempt references, selected Tool observation, immutable input, dispatch, progress, timeout, cancellation, raw-output reference, normalized result or failure, external-state classification, version, history | Registration state, Execution result, Execution state, external-system truth, worker lifecycle, Artifact content, approval authority |

The Aggregates MUST be persisted and versioned independently. A registration mutation MUST NOT mutate an invocation, and an invocation observation MUST NOT directly mutate registration health or lifecycle. Application coordination MAY issue a separate authorized command to the other Aggregate.

---

# 8. Tool Registration Aggregate Contract

The Tool Registration Aggregate MUST own:

* Registration ID, Tool ID, Tool Instance ID, and Tool version
* Extension ID, Extension Instance ID, extension version, package hash, and publisher observations
* capability descriptors and capability versions
* declared permissions, platform requirements, dependencies, and configuration reference
* lifecycle, trust, health, compatibility, and logical availability
* eligible worker associations and capacity observations
* Aggregate version and immutable transition history

Every identity MUST be explicit, assigned once, and immutable within a registration. File name, executable path, endpoint, display name, or worker address MUST NOT define Tool identity.

The tuple used to prevent registration ambiguity MUST include at least Tool ID, Tool Instance ID, and the registration's implementation-version scope. A duplicate identity with materially conflicting package, publisher, capability, or configuration facts MUST be rejected as `ToolRegistrationConflict`.

---

# 9. Tool Invocation Aggregate Contract

The Tool Invocation Aggregate MUST own:

* Tool Invocation ID and Aggregate version
* one Execution ID and one Execution Attempt ID as immutable references
* Tool ID, Tool Instance ID, Tool version, Registration ID, and capability version observations
* Worker ID, Host ID, or endpoint identity where applicable
* immutable normalized input snapshot and input hash
* Dispatch ID and dispatch idempotency key
* permission, approval, trust, health, compatibility, and policy observations used at validation
* progress, timeout, cancellation, normalization, and external-operation records
* at most one terminal normalized Tool Result or Tool Failure outcome
* immutable transition and late-result reconciliation history

One Tool Invocation MUST belong to exactly one Execution Attempt. Materially changed input, target, capability, Tool version, worker security scope, or dispatch purpose requires a new Tool Invocation ID. The Invocation MUST NOT receive or store an accepted Execution result.

---

# 10. Identity and Version Contract

Registration ID, Tool ID, Tool Instance ID, Tool Invocation ID, Dispatch ID, Worker ID, and external-operation identity MUST remain distinct.

Every successful Aggregate mutation MUST increment that Aggregate's version. Modifying commands MUST provide the target identity, expected version except initial creation, command identity where retryable, actor or trusted component, correlation, causation where known, and classification.

A stale Tool Registration mutation MUST return `ToolVersionConflict`. A stale Tool Invocation mutation MUST return `ToolInvocationVersionConflict`. Newer state MUST NOT be overwritten or merged by default.

---

# 11. Capability Contract

A Capability ID describes semantics rather than a Tool method, executable, endpoint, or provider operation. A Capability Descriptor MUST include:

* stable Capability ID and explicit capability version
* input and output contract references and their versions
* side-effect class
* idempotency class
* cancellation, timeout, and progress support
* required permission declarations
* supported platforms and dependencies
* expected Artifact and external-reference semantics
* external-state behavior, security classification, and deprecation state

Capability input and output MUST use provider-neutral values. Provider SDK, COM, protocol, process-library, and transport types MUST remain inside adapters.

Input MUST be structurally validated, bounded, classified, target-scoped, and secret-free before dispatch. Paths MUST be canonicalized against approved roots. Optional fields MUST have defined absence semantics.

Output MUST be treated as untrusted, versioned, bounded, classified, secret-free, and normalized. Large or binary content MUST use Artifact references. Missing required output or Artifact invalidates candidate success.

---

# 12. Capability Compatibility and Change

Capability semantics are versioned independently from Tool implementation versions. Incompatible major capability versions MUST be rejected. Active invocations MUST preserve the exact capability and Tool versions selected at creation.

A change to side effects, idempotency, permission meaning, required input, output meaning, cancellation guarantee, external-state behavior, or security classification is breaking unless the existing contract explicitly permits it. A breaking change requires a new capability version, compatibility tests, migration guidance, and preserved historical interpretation.

Tool substitution and fallback MUST preserve capability semantics, side-effect class, authorization, approval, trust requirement, target scope, classification, and required external-state guarantees.

---

# 13. Side Effects, Idempotency, and Permissions

Supported side-effect classes are `ReadOnly`, `DerivedWrite`, `WorkspaceWrite`, `RepositoryWrite`, `RemoteWrite`, `Destructive`, `Privileged`, and `Unknown`.

Supported idempotency classes are `Idempotent`, `ConditionallyIdempotent`, `NonIdempotent`, and `Unknown`.

Unknown side effect or idempotency MUST be treated conservatively. Declaration informs policy but MUST NOT grant permission or make retry safe. The effective invocation classification MAY become more restrictive after evaluating actual input and target.

Permission declaration MUST be distinct from permission grant. Authorization MUST be evaluated per invocation and scoped by project, repository, branch, path, capability, Tool, Tool Instance, worker, host, environment, network destination, classification, duration, purpose, and approval as applicable. Missing facts MUST deny protected use.

---

# 14. Tool Registration States

The normative lifecycle states are:

* `Discovered`
* `Inspecting`
* `Validating`
* `AwaitingTrust`
* `Registered`
* `Initializing`
* `Available`
* `Degraded`
* `Unavailable`
* `Stopping`
* `Stopped`
* `Blocked`
* `Invalid`
* `Failed`
* `Removed`

`Removed` is terminal for that registration. `Blocked`, `Invalid`, and `Failed` require an explicit corrective command path; none may become available by observation alone.

---

# 15. Tool Registration Transition Contract

The following transitions are normative. All unlisted transitions MUST return `InvalidToolTransition`.

| From | Allowed targets |
| ---- | --------------- |
| `Discovered` | `Inspecting`, `Blocked`, `Removed` |
| `Inspecting` | `Validating`, `Invalid`, `Blocked`, `Failed`, `Removed` |
| `Validating` | `AwaitingTrust`, `Registered`, `Invalid`, `Blocked`, `Failed` |
| `AwaitingTrust` | `Registered`, `Blocked`, `Invalid` |
| `Registered` | `Initializing`, `Validating`, `Blocked`, `Invalid`, `Removed` |
| `Initializing` | `Available`, `Degraded`, `Unavailable`, `Stopping`, `Blocked`, `Failed` |
| `Available` | `Degraded`, `Unavailable`, `Stopping`, `Blocked`, `Invalid` |
| `Degraded` | `Available`, `Unavailable`, `Stopping`, `Blocked`, `Invalid`, `Failed` |
| `Unavailable` | `Initializing`, `Validating`, `Stopping`, `Blocked`, `Invalid`, `Failed`, `Removed` |
| `Stopping` | `Stopped`, `Failed`, `Blocked` |
| `Stopped` | `Initializing`, `Validating`, `Blocked`, `Removed` |
| `Blocked` | `Validating`, `Registered`, `Stopped`, `Removed` |
| `Invalid` | `Inspecting`, `Validating`, `Removed` |
| `Failed` | `Validating`, `Initializing`, `Stopping`, `Blocked`, `Removed` |

`UnblockTool` MUST select only the evidence-supported target `Validating`, `Registered`, or `Stopped`; it MUST NOT transition directly to `Available`. `MarkToolFailed` MAY use only a listed transition and MUST preserve whether active external work remains. Recovery from `Invalid` requires corrected discovered material or configuration and reinspection or revalidation.

Every accepted transition MUST atomically preserve prior and resulting state, command, reason, actor, timestamp, source version, policy and evidence references, correlation, and produced Events.

---

# 16. Registration State Invariants

The implementation MUST enforce:

1. `Discovered` is neither trusted, registered, nor invocable.
2. Inspection SHOULD avoid executing Tool code where practical.
3. `AwaitingTrust` cannot initialize.
4. `Registered` is not operationally available.
5. `Initializing` is bounded and cannot receive normal invocation.
6. `Available` has valid trust, compatibility, configuration, dependencies, and acceptable current health.
7. `Degraded` exposes an explicit usable capability subset.
8. `Unavailable`, `Stopping`, `Stopped`, `Blocked`, `Invalid`, `Failed`, and `Removed` are excluded from normal resolution.
9. Blocking immediately prevents new resolution but does not prove active invocation stopped.
10. Removal preserves historical identity and Invocation readability.
11. Lifecycle history is immutable.
12. Trust, compatibility, and health remain distinct facts.

---

# 17. Trust, Compatibility, Health, and Availability

Trust levels are `BuiltIn`, `Trusted`, `Restricted`, `Untrusted`, `Blocked`, and `Unknown`. Trust decisions MUST identify decision scope, Tool and extension identity, versions, package hash where applicable, publisher, reviewer, rationale, restrictions, isolation, expiration, and timestamp. Decisions are immutable; a new decision supersedes an old decision.

Compatibility outcomes are `Compatible`, `CompatibleWithLimitations`, `Incompatible`, and `Unknown`. Evaluation MUST cover applicable Agent09, Tool contract, capability, operating system, architecture, runtime, external application, worker protocol, configuration, security policy, and Artifact format dimensions.

Health states are `Healthy`, `Degraded`, `Unhealthy`, `Unknown`, and `Stale`. A health observation MUST identify observed time, source, checked capabilities, dependency and worker observations, latency or queue depth where available, failure summary, and freshness deadline. Health is operational evidence, not authorization or external truth.

Logical availability MUST be computed from lifecycle, trust, compatibility, health freshness, platform, capability state, worker state, configuration, dependencies, and security policy. Security precedence MUST dominate performance, locality, cost, and fallback preference.

---

# 18. Tool Registration Application Service

The Tool Registration Application Service MUST:

1. identify and authorize caller or trusted discovery producer
2. validate descriptor references, identity, classification, and request bounds
3. load the authoritative Registration Aggregate and policy inputs
4. invoke one Domain command per mutation
5. persist Aggregate changes and outbox records atomically
6. invoke discovery, inspection, initialization, shutdown, and health Ports outside the Aggregate transaction
7. reconcile partial external outcomes through explicit commands
8. preserve package, extension, worker, configuration, correlation, and causation identities
9. record mandatory audit evidence
10. normalize adapter and Infrastructure failures

It MUST NOT execute untrusted code during metadata-only discovery, mutate registration fields directly, infer trust from signature, infer availability from registration, or make external lifecycle calls appear atomic with persistence.

---

# 19. Tool Invocation Application Service

The Tool Invocation Application Service MUST:

1. accept invocation requests only from an authorized application boundary, normally the Execution Application Service
2. validate Execution and Attempt references as correlation and ownership inputs, not as state delegated to Tool
3. resolve or validate Tool selection through the capability resolver
4. authorize capability, target, Tool, worker, isolation, secret-reference use, and external disclosure
5. persist invocation identity and dispatch intent before external dispatch
6. invoke provider-neutral adapter or worker Ports outside the Aggregate transaction
7. collect, classify, bound, redact, and normalize external observations
8. persist result, failure, timeout, cancellation, and Unknown outcomes through Domain commands
9. expose candidate Tool results and Events without accepting an Execution result
10. recover in-flight work after restart or ownership loss

It MUST NOT mutate Execution, Workflow, or Task; call another Tool to satisfy an invocation; accept an Execution result; treat Event delivery as authority; or blindly retry uncertain side effects.

---

# 20. Common Command Contract

All modifying commands MUST perform structural validation, caller authorization, idempotency lookup where applicable, expected-version validation, current-state validation, and policy evaluation before protected mutation.

An identical duplicate MUST return the prior semantic result when retained. A duplicate identity with materially different payload MUST return an idempotency conflict. A rejected command MUST produce no successful mutation or success Event.

External operations MUST occur after durable intent unless the operation is demonstrably observational and recovery-safe. Their result MUST be committed by a later command; Application Services MUST NOT hold a local Aggregate transaction open across an external call.

---

# 21. Registration Discovery and Validation Commands

## 21.1 DiscoverTool

Requirement ID: `SPEC-0440-CMD-001`.

The command MUST require a discovery source, descriptor or endpoint reference, observed time, classification, command identity, and correlation. It MUST validate source authorization, reference safety, and identity uniqueness without activating Tool code. Success MUST create or idempotently return a `Discovered` registration and emit `ToolDiscovered`.

## 21.2 InspectTool

Requirement ID: `SPEC-0440-CMD-002`.

From `Discovered` or corrected `Invalid`, the command MUST durably enter `Inspecting` before adapter inspection. Inspection MUST collect descriptor, extension, package, identity, version, capability, permission, platform, signature, and hash observations through a bounded Port. Its completion MUST be recorded through `ValidateTool`, `MarkToolInvalid`, `BlockTool`, or `MarkToolFailed`; inspection output alone grants no authority. `ToolInspectionStarted` MUST be emitted when inspection starts.

## 21.3 ValidateTool

Requirement ID: `SPEC-0440-CMD-003`.

Validation MUST evaluate descriptor structure, identity, duplicate conflict, Tool and capability versions, input and output contracts, package integrity, extension identity, compatibility, permissions, platform, dependencies, configuration, trust need, and security policy. It MUST record policy version and evidence.

The evidence-supported outcome MUST be `AwaitingTrust`, `Registered`, `Invalid`, `Blocked`, or `Failed`. Success MUST emit `ToolValidated` and, when applicable, `ToolAwaitingTrust`, `ToolRegistered`, `ToolValidationFailed`, `ToolMarkedInvalid`, or `ToolBlocked` atomically with the resulting state.

## 21.4 RecordToolTrustDecision

Requirement ID: `SPEC-0440-CMD-004`.

The command MUST require authorized reviewer, exact identity and version scope, package hash where applicable, trust level, rationale, permission restrictions, isolation requirement, expiration, expected version, and audit availability. It MUST preserve the immutable decision and emit `ToolTrustDecisionRecorded`.

A permitting decision MAY move `AwaitingTrust` to `Registered` only when all non-trust validation passed. A blocking or revoked decision MUST move eligible state to `Blocked`. Trust MUST NOT grant invocation permission.

## 21.5 RegisterTool

Requirement ID: `SPEC-0440-CMD-005`.

The command MUST require completed validation, known acceptable trust, compatible capability contracts, valid configuration reference, explicit permissions, and unique identity. It MUST reject `Invalid`, incompatible, or blocked material. Success MUST establish `Registered`, freeze the validated registration snapshot, and emit `ToolRegistered`. Registration MUST NOT initialize or make the Tool available.

---

# 22. Registration Operational Lifecycle Commands

## 22.1 InitializeTool

Requirement ID: `SPEC-0440-CMD-006`.

From `Registered`, `Stopped`, or an explicitly recoverable `Unavailable` or `Failed` state, the command MUST revalidate trust, compatibility, configuration, dependencies, platform, worker, package identity, and expected version. It MUST persist `Initializing` and emit `ToolInitializationStarted` before invoking the bounded initialization Port.

Initialization completion MUST use `MarkToolAvailable`, `MarkToolDegraded`, `MarkToolUnavailable`, `BlockTool`, or `MarkToolFailed`. Partial initialization MUST be cleaned up or retained as explicit recovery evidence.

## 22.2 MarkToolAvailable

Requirement ID: `SPEC-0440-CMD-007`.

The command MUST require successful initialization or recovery evidence, current acceptable health, valid trust and compatibility, valid configuration, required capabilities initialized, worker eligibility where applicable, and current version. It MUST transition `Initializing` or `Degraded` to `Available` and emit `ToolBecameAvailable`.

## 22.3 MarkToolDegraded

Requirement ID: `SPEC-0440-CMD-008`.

The command MUST identify reason, health evidence, affected capabilities, remaining usable capabilities, freshness, expected duration where known, and policy version. At least one usable capability MUST remain. Success MUST transition an eligible state to `Degraded` and emit `ToolBecameDegraded`.

## 22.4 MarkToolUnavailable

Requirement ID: `SPEC-0440-CMD-009`.

The command MUST preserve reason, evidence, affected capabilities, active Invocation references where known, and expected duration. Success MUST enter `Unavailable`, exclude the registration from new resolution, and emit `ToolBecameUnavailable`. It MUST NOT mutate, cancel, fail, or classify active Tool Invocations.

## 22.5 RecordToolHealth

Requirement ID: `SPEC-0440-CMD-010`.

The command MUST validate source, identity, observed time, freshness, health state, checked capability subset, worker and dependency observations, and duplicate or out-of-order status. It MUST emit `ToolHealthObserved` when accepted.

Health recording MAY cause an allowed availability transition only when the corresponding availability policy decision is included and current. Otherwise a separate lifecycle command MUST apply the state change. A stale observation MUST NOT replace a newer current observation.

## 22.6 StopTool

Requirement ID: `SPEC-0440-CMD-011`.

The command MUST require authorization, stop reason, drain or cancellation policy, active Invocation observation, timeout, expected version, and command identity. It MUST enter `Stopping`, prevent new resolution and dispatch, emit `ToolStopping`, then invoke shutdown coordination outside the transaction. It MUST NOT declare active external operations stopped merely because the adapter closed.

## 22.7 MarkToolStopped

Requirement ID: `SPEC-0440-CMD-012`.

The command MUST require shutdown completion evidence, resource cleanup observations, active Invocation classification, and no unresolved lifecycle cleanup hidden as success. It MUST transition `Stopping` to `Stopped` and emit `ToolStopped`. Unknown active operation state remains owned by each Invocation and MUST be reconciled separately.

---

# 23. Registration Governance and Maintenance Commands

## 23.1 BlockTool

Requirement ID: `SPEC-0440-CMD-013`.

Blocking MUST require authorized actor or security policy, reason, evidence, scope, effective time, expected version, and audit. It MUST enter `Blocked`, prevent initialization, resolution, and new dispatch, and emit `ToolBlocked`. Active Invocations MUST be enumerated for separate cancellation, isolation, or recovery decisions; blocking MUST NOT rewrite their outcomes.

## 23.2 UnblockTool

Requirement ID: `SPEC-0440-CMD-014`.

The command MUST require authorized actor, resolved block evidence, current package and trust facts, compatibility and security revalidation, expected version, and audit. It MAY transition only to `Validating`, `Registered`, or `Stopped` according to evidence and MUST emit `ToolUnblocked`. It MUST NOT transition directly to `Available`.

## 23.3 MarkToolInvalid

Requirement ID: `SPEC-0440-CMD-015`.

The command MUST identify invalid descriptor, identity, capability, package, compatibility, or required-metadata evidence. It MUST enter `Invalid`, exclude the Tool from resolution, and emit `ToolMarkedInvalid`. Existing historical Invocations remain readable.

## 23.4 MarkToolFailed

Requirement ID: `SPEC-0440-CMD-016`.

The command MUST record lifecycle operation, normalized failure, evidence, cleanup status, retryability observation, and external-state uncertainty. It MUST use an allowed transition to `Failed` and emit `ToolFailed`. Invocation failures MUST use Invocation commands rather than this registration command.

## 23.5 RemoveTool

Requirement ID: `SPEC-0440-CMD-017`.

Removal MUST require authorization, retention decision, expected version, and either no unsafe active Invocation or an explicit handling plan. It MUST stop new use, preserve identity, versions, capability and trust history, Invocation readability, audit, and tombstone where required; enter `Removed`; and emit `ToolRemoved`.

## 23.6 RegisterToolCapability

Requirement ID: `SPEC-0440-CMD-018`.

The command MUST require a complete versioned Capability Descriptor, validated contracts, permissions, side effects, idempotency, platform support, expected version, and compatibility decision. Duplicate identical registration MUST be idempotent; conflicting semantics MUST be rejected. Success MUST emit `ToolCapabilityRegistered`.

A capability addition or change affecting security-sensitive registration facts MUST force revalidation and MUST NOT become resolvable until availability policy passes.

## 23.7 DisableToolCapability

Requirement ID: `SPEC-0440-CMD-019`.

The command MUST identify capability and version, reason, effective time, active Invocation observations, expected version, and replacement where known. It MUST exclude the capability from new resolution, preserve history, and emit `ToolCapabilityDisabled`. Active Invocations retain their selected descriptor and are handled separately.

## 23.8 UpdateToolCompatibility

Requirement ID: `SPEC-0440-CMD-020`.

The command MUST record each evaluated dimension, required and observed versions, result, limitation, severity, evidence, observed time, and policy version. It MUST emit `ToolCompatibilityChanged` when current compatibility changes. Incompatible or Unknown required dimensions MUST prevent normal availability and MAY require an allowed lifecycle command atomically when policy decides.

## 23.9 AssociateToolWorker

Requirement ID: `SPEC-0440-CMD-021`.

The command MUST validate worker identity, authentication observation, trust, protocol, Tool and capability inventory, package hash where applicable, project and repository scope, platform, resource limits, health freshness, expected version, and uniqueness. Success MUST emit `ToolWorkerAssociated`.

## 23.10 DisassociateToolWorker

Requirement ID: `SPEC-0440-CMD-022`.

The command MUST record reason, active Invocation observations, replacement eligibility, expected version, and external-state risk. It MUST emit `ToolWorkerDisassociated`. It MUST NOT imply worker operations stopped or failed; affected Invocations require status inspection or Unknown classification.

---

# 24. Tool Invocation States

The normative Invocation states are:

* `Created`
* `Validating`
* `Ready`
* `Dispatching`
* `Running`
* `AwaitingResult`
* `AwaitingNormalization`
* `Cancelling`
* `Cancelled`
* `TimedOut`
* `Failed`
* `Succeeded`
* `Unknown`
* `Superseded`
* `Archived`

`Cancelled`, `TimedOut`, `Failed`, `Succeeded`, `Unknown`, and `Superseded` are terminal operational outcomes. `Unknown` remains subject to append-only reconciliation. `Archived` is retention state and not deletion.

---

# 25. Tool Invocation Transition Contract

The following transitions are normative. All unlisted transitions MUST return `ToolInvocationInvalidState`.

| From | Allowed targets |
| ---- | --------------- |
| `Created` | `Validating`, `Cancelled`, `Superseded`, `Failed` |
| `Validating` | `Ready`, `Cancelled`, `Superseded`, `Failed` |
| `Ready` | `Dispatching`, `Cancelled`, `Superseded`, `Failed` |
| `Dispatching` | `Running`, `AwaitingResult`, `AwaitingNormalization`, `Cancelling`, `TimedOut`, `Unknown`, `Superseded`, `Failed` |
| `Running` | `AwaitingResult`, `AwaitingNormalization`, `Cancelling`, `TimedOut`, `Unknown`, `Superseded`, `Failed`, `Succeeded` |
| `AwaitingResult` | `AwaitingNormalization`, `Cancelling`, `TimedOut`, `Unknown`, `Superseded`, `Failed`, `Succeeded` |
| `AwaitingNormalization` | `Cancelling`, `TimedOut`, `Unknown`, `Superseded`, `Failed`, `Succeeded` |
| `Cancelling` | `Cancelled`, `TimedOut`, `Unknown`, `Failed` |
| `Cancelled` | `Archived` |
| `TimedOut` | `Archived` |
| `Failed` | `Archived` |
| `Succeeded` | `Archived` |
| `Unknown` | `Archived` |
| `Superseded` | `Archived` |

`Created` or `Validating` to `Cancelled` represents cancellation before dispatch. `Dispatching` to `TimedOut` is permitted only when timeout evidence also establishes the Invocation's terminal local classification; uncertain submission MUST use `Unknown`. Supersession MUST preserve external effects and MUST use `Unknown` instead when outcome uncertainty remains material.

A terminal outcome MUST NOT be rewritten by a late result. Reconciliation MAY append evidence and notify Execution, but accepting that evidence into an Execution remains outside Tool.

---

# 26. Invocation State Invariants

The implementation MUST enforce:

1. `Created` has no external operation or terminal outcome.
2. `Ready` has passed current validation and has immutable normalized input and dispatch identity.
3. External dispatch begins only from `Dispatching` after durable intent.
4. At most one primary external operation is attached unless a documented adapter contract represents one logical operation with multiple references.
5. Progress is observational and never proves success.
6. `Succeeded` contains one immutable normalized candidate Tool Result.
7. `Failed` contains one normalized Tool Failure supported by evidence.
8. `TimedOut` preserves whether external work may continue.
9. `Cancelled` has no successful terminal Tool Result and does not imply rollback.
10. `Unknown` is neither success nor confirmed failure and preserves dispatch and external-operation identity.
11. Exactly one terminal operational classification is authoritative.
12. Execution result acceptance never occurs in this Aggregate.

---

# 27. Invocation Creation and Validation Commands

## 27.1 CreateToolInvocation

Requirement ID: `SPEC-0440-CMD-023`.

The command MUST require Tool Invocation ID or creation request, Execution ID, Execution Attempt ID, current Tool resolution observation, capability and version, normalized input, timeout, effective idempotency, authorization scope, approval reference where applicable, classification, dispatch key, command idempotency key, and correlation.

It MUST validate identity uniqueness, one-Attempt binding, input bounds, secret exclusion, Tool-resolution integrity, and materially identical duplicate behavior. Success MUST create `Created`, freeze identity observations, emit `ToolInvocationCreated`, and atomically persist the outbox record.

## 27.2 ValidateToolInvocation

Requirement ID: `SPEC-0440-CMD-024`.

The command MUST enter or evaluate `Validating` and validate current registration availability, capability match, input contract, project, repository, branch, path, network, process and desktop scope, Tool and worker trust, compatibility, health freshness, authorization, approval, classification, isolation, timeout, cancellation, idempotency, capacity, and lease requirements.

Allowed decisions are ReadyEligible, ApprovalRequired, Unauthorized, ToolUnavailable, WorkerUnavailable, CapabilityMismatch, InvalidInput, IsolationUnavailable, CapacityUnavailable, PolicyRejected, and Failed. Success MUST emit `ToolInvocationValidated`; durable rejection MUST emit `ToolInvocationValidationFailed`. Validation MUST NOT dispatch.

## 27.3 MarkToolInvocationReady

Requirement ID: `SPEC-0440-CMD-025`.

The command MUST require a current successful validation decision, immutable input, valid dispatch key, no cancellation, current approval and authority, and expected version. It MUST transition `Validating` to `Ready` and emit `ToolInvocationMarkedReady`.

---

# 28. Invocation Dispatch and Operation Commands

## 28.1 DispatchToolInvocation

Requirement ID: `SPEC-0440-CMD-026`.

The command MUST require `Ready`, current availability and authority, valid approval, capacity and resource lease, no cancellation, matching input hash and dispatch key, and expected version. It MUST persist `Dispatching`, Dispatch Record, and `ToolInvocationDispatchStarted` before external dispatch.

The Application Service MUST then invoke the selected adapter or worker with the same dispatch identity. Response loss MUST cause status lookup or recovery, not blind creation of another operation.

## 28.2 AttachExternalOperation

Requirement ID: `SPEC-0440-CMD-027`.

The command MUST validate Invocation, Dispatch, Tool, worker, operation type and identity, start observation, protocol version, endpoint identity where safe, and duplicate consistency. It MUST store the reference as early as practical and emit `ToolInvocationExternalOperationAttached`.

An identical attachment MUST be idempotent. A conflicting operation identity MUST return `ToolInvocationDispatchConflict`, preserve both observations, and require recovery. Attachment MUST NOT report success.

## 28.3 RecordToolInvocationStarted

Requirement ID: `SPEC-0440-CMD-028`.

The command MUST correlate Invocation, Dispatch, registration, worker, external operation, observed start, and current ownership. It MUST reject stale or mismatched starts and tolerate identical duplicates. Success MUST transition to `Running` and emit `ToolInvocationStarted`.

## 28.4 RecordToolInvocationProgress

Requirement ID: `SPEC-0440-CMD-029`.

Progress MUST be bounded, secret-free, classification-safe, attributable, sequence-aware, and associated with the current Invocation. Duplicate or out-of-order progress MAY be acknowledged or ignored. Accepted progress MAY emit `ToolInvocationProgressed`.

Progress MUST NOT extend a deadline silently, change terminal state, prove completion, mutate Execution, or contain unrestricted output.

## 28.5 MarkToolInvocationAwaitingResult

Requirement ID: `SPEC-0440-CMD-030`.

The command MUST require evidence that dispatch or active work occurred and that result payload, stream completion, process output, Artifact registration, or final status remains pending. It MUST preserve external-operation identity, transition an eligible state to `AwaitingResult`, and emit `ToolInvocationAwaitingResult`. Success MUST NOT be assumed.

---

# 29. Output, Normalization, and Outcome Commands

## 29.1 RecordRawToolOutput

Requirement ID: `SPEC-0440-CMD-031`.

The command MUST validate source, Invocation and operation identity, bounds, classification, content policy, redaction status, content hash, Artifact reference where large, timestamps, and expected version. Raw output MUST be retained only when policy permits and MUST emit `ToolInvocationOutputReceived` when durably recorded.

Raw output MUST NOT become a normalized result automatically. Plaintext secrets, unrestricted environment, and sensitive full output MUST NOT be stored in ordinary Aggregate state.

## 29.2 NormalizeToolOutput

Requirement ID: `SPEC-0440-CMD-032`.

The command MUST transition eligible state to `AwaitingNormalization` and emit `ToolInvocationNormalizationStarted` before or with durable normalization intent. It MUST evaluate source format and version, capability output contract, status, required fields, exit or provider status, Artifact and external references, bounds, secret redaction, classification, and failure mapping.

Allowed outcomes are CandidateResult, NormalizedFailure, InvalidOutput, or ExternalStateUnknown. Normalization MUST be deterministic for identical policy version and input evidence where practical and MUST preserve transformation provenance. It MUST NOT accept an Execution result.

## 29.3 RecordToolResult

Requirement ID: `SPEC-0440-CMD-033`.

The command MUST require an active or normalization-eligible Invocation, matching identity, one immutable normalized candidate Tool Result, valid capability output, valid required Artifact references, external-state classification, duplicate and lateness decision, and expected version.

Success MUST transition to `Succeeded`, persist the candidate Tool Result, and emit `ToolInvocationSucceeded`. The result MUST be described as candidate Tool output. It MUST NOT complete or mutate Execution, Workflow, or Task and MUST NOT claim Execution acceptance.

## 29.4 RecordToolFailure

Requirement ID: `SPEC-0440-CMD-034`.

The command MUST require normalized category, evidence, summary, protected detail reference, retryability observation, external-state classification, Tool and worker diagnostics references, policy version, and expected version. It MUST transition to `Failed` only for evidence-supported failure and emit `ToolInvocationFailed`.

Timeout, cancellation, authorization denial, approval requirement, and Unknown MUST retain distinct semantics and MUST NOT be collapsed into generic failure.

---

# 30. Timeout, Cancellation, Unknown, and Retention Commands

## 30.1 RecordToolTimeout

Requirement ID: `SPEC-0440-CMD-035`.

The command MUST require an applicable expired deadline from the abstract clock, active state, timeout type, no prior equivalent timeout, external-operation observation, policy decision, and expected version. It MUST record timeout once and emit `ToolInvocationTimedOut`.

It MAY transition to `TimedOut` only when the local terminal classification is supported, or to `Unknown` when submission or external effect cannot be determined. Cancellation MAY be requested separately. Timeout MUST NOT imply external failure or safe retry.

## 30.2 RequestToolInvocationCancellation

Requirement ID: `SPEC-0440-CMD-036`.

The command MUST require authorized initiator or cause, reason, scope, cancellation support observation, force permission where applicable, command identity, and expected version. It MUST persist cancellation intent before propagation, transition to `Cancelling` or directly to `Cancelled` when definitively before dispatch, and emit `ToolInvocationCancellationRequested`.

Adapter cancellation MUST occur outside the transaction. Cancellation MUST NOT imply rollback, external failure, Execution cancellation completion, or permission to discard partial evidence.

## 30.3 CompleteToolInvocationCancellation

Requirement ID: `SPEC-0440-CMD-037`.

The command MUST validate adapter cancellation outcome, external-operation status, partial Artifacts, cleanup, side effects, timeout, and uncertainty. Allowed outcomes are `Cancelled`, remain `Cancelling`, `TimedOut`, `Unknown`, or evidence-supported `Failed`. Confirmed cancellation MUST emit `ToolInvocationCancelled`.

`AlreadyCompleted` MUST be reconciled through result or failure commands rather than rewritten as cancellation.

## 30.4 MarkToolInvocationUnknown

Requirement ID: `SPEC-0440-CMD-038`.

The command MUST require evidence that required external outcome cannot be determined, preserve Dispatch and operation identities, target, side effects, idempotency, last observations, contradictions, and recovery guidance, and transition to `Unknown`. It MUST emit `ToolInvocationStateBecameUnknown` and block unsafe redispatch.

## 30.5 SupersedeToolInvocation

Requirement ID: `SPEC-0440-CMD-039`.

The command MUST require authorized supersession cause, replacement Attempt or Invocation reference where applicable, current operation classification, evidence, and expected version. It MUST preserve external side effects and transition only when the Invocation is obsolete and no material outcome uncertainty is concealed. Success MUST emit `ToolInvocationSuperseded`.

Supersession MUST NOT accept the replacement Execution result or change the old Invocation's external effects.

## 30.6 ArchiveToolInvocation

Requirement ID: `SPEC-0440-CMD-040`.

Archival MUST require a terminal operational state, no unresolved mutable coordination, retention eligibility, and authorization where required. It MUST preserve identity, input hash and references, dispatch, progress summary, raw-output references, result or failure, timeout, cancellation, external state, late evidence, transitions, audit references, and classification; enter `Archived`; and emit `ToolInvocationArchived`.

---

# 31. Tool Resolution Contract

Requirement ID: `SPEC-0440-POL-001`.

Capability resolution MUST accept a provider-neutral requirement containing Capability ID and version constraints, project and target scope, platform, side-effect and idempotency requirements, trust minimum, permission and approval observations, classification, locality preference, resource needs, and time.

It MUST evaluate current registration lifecycle, capability enablement, health freshness, trust, compatibility, configuration, dependencies, worker trust and health, capacity, platform, authorization, approval, target scope, and isolation availability.

Allowed outcomes are Resolved, NoCompatibleTool, NoAuthorizedTool, NoHealthyTool, ApprovalRequired, PlatformUnavailable, Ambiguous, Blocked, and Deferred. A resolved result MUST preserve Tool, Tool Instance, Registration, Tool version, capability version, worker, trust, health, compatibility, policy version, rationale, and observed time.

Resolution MUST be deterministic for identical facts and policy version. Ambiguity MUST fail explicitly. Local placement MAY influence preference but MUST NOT weaken trust, authorization, compatibility, or security. A resolution is an observation and MUST be revalidated before dispatch.

---

# 32. Dispatch and Invocation Idempotency Policy

Requirement ID: `SPEC-0440-POL-002`.

Every dispatch key MUST be unique within Invocation, Execution Attempt, capability, input hash, Tool instance, worker, and target scope. It MUST NOT be reused for materially different work.

The policy MUST return DispatchNew, ReturnExistingOperation, OperationStillRunning, ReconcileUnknownDispatch, RejectConflict, or Deny. An identical duplicate SHOULD locate the existing Invocation or operation. A conflicting payload MUST be rejected and audited where suspicious.

An idempotency key does not make a non-idempotent capability safe. Host restart, response loss, lease loss, and Event redelivery MUST use status lookup and persisted identity before any redispatch.

---

# 33. Tool Policies

## 33.1 Tool Validation Policy

Requirement ID: `SPEC-0440-POL-003`.

The policy MUST evaluate descriptor, identities, versions, capability contracts, package integrity, trust need, compatibility, permissions, dependencies, platform, configuration, worker association, and security. Decisions are Valid, AwaitingTrust, Invalid, Blocked, or Failed with reason codes.

## 33.2 Tool Availability Policy

Requirement ID: `SPEC-0440-POL-004`.

The policy MUST evaluate lifecycle, health and freshness, trust and expiration, compatibility, worker, configuration, dependencies, capability subset, isolation, and security. Decisions are Available, Degraded, Unavailable, Blocked, or Invalid.

## 33.3 Invocation Validation Policy

Requirement ID: `SPEC-0440-POL-005`.

The policy MUST evaluate Tool availability, capability match, normalized input, effective permissions, approval, project and target scope, canonical paths, network, process, worker, isolation, timeout, idempotency, side effects, capacity, lease, cancellation, and classification. Missing safety facts MUST deny dispatch.

## 33.4 Output Normalization Policy

Requirement ID: `SPEC-0440-POL-006`.

The policy MUST evaluate raw format and version, output contract, exit or provider status, required fields, Artifacts, external references, secret redaction, classification, size, failure mapping, and external-state certainty. It MUST return CandidateResult, NormalizedFailure, InvalidOutput, or Unknown.

## 33.5 Cancellation Policy

Requirement ID: `SPEC-0440-POL-007`.

The policy MUST evaluate Invocation state, support level, side effects, operation state, timeout, force permission, cleanup, lease, worker connectivity, and Human authority. Decisions MAY include CancelBeforeDispatch, Propagate, AwaitCompletion, VerifyExternalState, Unsupported, Unknown, or Fail with evidence.

## 33.6 Failure Policy

Requirement ID: `SPEC-0440-POL-008`.

The policy MUST normalize adapter and provider failures while preserving timeout, cancellation, authorization, approval, policy rejection, resource exhaustion, invalid output, confirmed external failure, transient failure, permanent failure, and Unknown distinctions. Retryability is an observation for Execution policy, not Tool retry authority.

## 33.7 Isolation Policy

Requirement ID: `SPEC-0440-POL-009`.

The policy MUST evaluate Tool and worker trust, requested permissions, native dependencies, crash and resource risk, side effects, platform, network, data classification, desktop needs, and project policy. Decisions are InProcessAllowed, IsolatedProcessRequired, RemoteWorkerRequired, StrongerIsolationRequired, or Denied.

Only `BuiltIn` or explicitly `Trusted` Tools MAY be eligible for in-process execution. Eligibility still does not grant permission.

## 33.8 Capacity and Resource Policy

Requirement ID: `SPEC-0440-POL-010`.

The policy MUST evaluate global, Tool, capability, project, worker, repository, path, desktop-session, application, and weighted resource limits. Decisions are Admit, Queue, Defer, RejectOverloaded, or RequireExclusiveLease. Queues MUST be bounded and report backpressure.

All policies MUST be provider-neutral, versioned, deterministic for identical facts, I/O-free during Domain evaluation, rationale-producing, default-safe, and subordinate to security and Human authority.

---

# 34. Registration Repository Port

Requirement ID: `SPEC-0440-REP-001`.

The logical Tool Registration Repository MUST support create, load by Registration ID, lookup by Tool identity, save with expected version, existence and uniqueness checks, load removed or historical registration, load transition and trust history, and discover registrations by lifecycle, capability, worker, health freshness, and compatibility for bounded coordination.

Load outcomes MUST include Found, NotFound, Removed, DeletedTombstone, AccessDenied, StorageUnavailable, CorruptedState, and UnsupportedVersion. A partial or corrupt Aggregate MUST NOT be returned as valid.

Save input MUST include complete Aggregate, expected version, pending Events, correlation, classification, and transaction context. Outcomes MUST include Saved, VersionConflict, DuplicateIdentity, ConstraintViolation, StorageUnavailable, and TransactionFailed.

---

# 35. Invocation Repository Port

Requirement ID: `SPEC-0440-REP-002`.

The logical Tool Invocation Repository MUST support create, load, save with expected version, existence lookup, archived access, transition and reconciliation history, and bounded discovery of Ready, Dispatching, Running, AwaitingResult, AwaitingNormalization, Cancelling, Unknown, and timeout-due Invocations.

It MUST preserve Execution and Attempt references, selected registration observation, immutable input, Dispatch Record, external-operation references, progress according to retention policy, normalization provenance, result or failure, timeout, cancellation, external state, version, classification, and history.

Repository query results are recovery candidates only. Each candidate MUST be authoritatively loaded and policy-re-evaluated before mutation or external action.

---

# 36. Capability Catalog and Health Ports

## 36.1 Capability Catalog

Requirement ID: `SPEC-0440-REP-003`.

The Catalog MUST expose versioned, provider-neutral capability descriptors and current resolvability observations. It MAY be derived and eventually consistent, but MUST report source version, freshness, projection lag, and disabled or deprecated status. It MUST NOT grant authorization or replace authoritative registration load before dispatch.

## 36.2 Health Observation Port

Requirement ID: `SPEC-0440-REP-004`.

The Port MUST perform bounded health inspection and return Tool, capability, dependency, worker, observed time, freshness, latency, queue, resource, and failure observations. It MUST distinguish check failure from Tool unhealthiness and MUST NOT execute destructive capability work as a health check.

---

# 37. Tool Lifecycle Integration Ports

Requirement ID: `SPEC-0440-REP-005`.

Provider-neutral Ports MUST exist for discovery, descriptor inspection, initialization, shutdown, and runtime status inspection. Each operation MUST define identity, timeout, cancellation, operation reference, correlation, normalized outcome, failure, and Unknown behavior.

Discovery and inspection MUST return metadata and integrity observations without exposing provider types. Initialization and shutdown MUST report partial completion and cleanup uncertainty. Adapter failure MUST NOT directly mutate the Registration Aggregate.

---

# 38. Tool Operation Port

Requirement ID: `SPEC-0440-REP-006`.

The Tool Operation Port MUST support provider-neutral dispatch, existing-operation lookup by dispatch identity, status inspection, progress and output observation, cancellation, cleanup observation, and result collection.

Requests MUST include Invocation and Dispatch identities, capability and version, immutable input or references, deadline, cancellation context, exact granted scope, isolation profile, classification, worker where selected, and correlation. Responses MUST include stable operation identity, normalized status, timing, progress or output references, cancellation support, external-state certainty, and protected diagnostics reference.

The Port MUST NOT expose an operation that accepts an Execution result, mutates Execution, sequences another Tool, or returns provider SDK types. Unknown transport outcome MUST remain explicit.

---

# 39. Remote Worker Coordination Port

Requirement ID: `SPEC-0440-REP-007`.

The Port MUST support authenticated worker inventory, trust and posture observation, protocol compatibility, scoped capability and Tool inventory, resource and desktop-session observation, dispatch, status lookup, cancellation, heartbeat, Artifact transfer by reference, and operation reconciliation.

Every remote request MUST bind Worker ID, Host identity, Tool and package versions, project and repository scope, capability, operation and dispatch IDs, replay protection, classification, and deadline. Secure transport and endpoint validation are mandatory.

Worker disconnect, heartbeat expiry, or transport timeout MUST NOT prove operation failure. Artifact identity and integrity MUST be verified independently. Worker substitution MUST be denied when workspace locality, desktop state, authorization, lease, or non-idempotent uncertainty makes substitution unsafe.

---

# 40. Supporting Ports

Requirement ID: `SPEC-0440-REP-008`.

The Application Layer MAY depend on provider-neutral Ports for authorization, Approval observation, Secret Reference resolution, Artifact metadata and integrity, abstract time, identity, audit, Event publication, configuration snapshots, scheduling wake-up, lease management, process isolation, filesystem roots, network enforcement, and external-state verification.

Tool MUST NOT mutate Artifact lifecycle. It MAY request authorized Artifact registration or lookup through a Port and store returned references. Provider-specific and Infrastructure-specific types MUST remain inside adapters.

---

# 41. Lease and Concurrency Contract

Requirement ID: `SPEC-0440-REP-009`.

A Tool coordination lease MAY bind Tool Instance, capability, worker, resource key, Invocation, holder, fencing identity, acquisition, renewal, and expiration. Resource keys MAY represent repository write workspace, path, desktop session, application instance, device, or exclusive Tool.

Only the current fenced holder MAY initiate dispatch under the resource. Lease loss MUST stop new dispatch and mutable coordination by the stale holder but MUST NOT imply external work stopped. A new holder MUST load authoritative Invocation state and recover before acting.

Lease operations MUST support acquire, renew, inspect, release, conflict, and expiration outcomes. Aggregate expected version remains mandatory; lease state MUST NOT overwrite Domain concurrency.

The implementation MUST safely handle duplicate registration, concurrent health updates, removal during resolution, blocking during dispatch, cancellation during dispatch, timeout versus result, worker loss during result, late result after replacement, two writes to one workspace, and two desktop operations on one application.

---

# 42. MCP Normalization Contract

Requirement ID: `SPEC-0440-MCP-001`.

An MCP-backed Tool MUST be represented as an ordinary Tool Registration and Tool Invocation after normalization. MCP endpoint, server identity, advertised Tool name, request ID, protocol version, and schema version MAY be preserved as adapter observations but MUST NOT replace Agent09 identities.

MCP metadata, schemas, resources, and output are untrusted. Registration MUST validate endpoint authentication and trust, descriptor bounds, Capability ID mapping, input and output contract compatibility, permission and side-effect mapping, cancellation support, timeout, project and classification scope, and rate or resource limits.

Invocation MUST pass the same authorization, approval, isolation, dispatch idempotency, result normalization, secret exclusion, audit, Unknown, and late-result rules as any other Tool. MCP MUST NOT bypass Tool Host, expose arbitrary server capabilities as authorized, or permit an MCP server to call another Agent09 Tool.

An MCP schema or advertised semantic change MUST trigger compatibility revalidation. Unknown or unrepresentable side effects, permissions, or output semantics MUST be rejected or classified conservatively.

---

# 43. Process Isolation and Permission Enforcement

Requirement ID: `SPEC-0440-SEC-001`.

An external process request MUST use a validated executable identity, structured argument list, approved working directory, environment allowlist, explicit identity, output and resource limits, timeout, cancellation, filesystem scope, and network policy. Shell string concatenation from untrusted input MUST NOT be used. Shell use requires explicit policy and equivalent injection controls.

Untrusted or `Restricted` Tool code MUST execute in the isolation required by policy with scoped identity, no direct Agent09 operational-store access, bounded filesystem and network, bounded resources, and no unrelated secret enumeration. Crash or process-tree disappearance MUST be classified through evidence and MUST NOT prove side-effect failure.

The adapter MUST receive an exact granted permission set, not the Tool's declaration. Any attempt to broaden target, path, network, secret, process, worker, or desktop scope MUST fail closed and be observable.

---

# 44. Filesystem Security Boundary

Requirement ID: `SPEC-0440-SEC-002`.

Filesystem capability input MUST identify approved root, canonical target, operation, overwrite or deletion policy, content or Artifact reference, classification, and expected prior state where required.

The adapter MUST prevent traversal, symlink or junction escape, wildcard expansion from untrusted input, unauthorized root crossing, and classification downgrade. Writes SHOULD be atomic where practical and MUST be followed by required existence, hash, size, or content verification. Destructive deletion and sensitive overwrite MUST require explicit permission, applicable approval, and audit.

Timeout, process failure, or lost response during a write MUST preserve uncertain file state and operation evidence. A retry MUST first inspect target identity and content when duplicate write could be harmful.

---

# 45. Repository and Git Security Boundary

Requirement ID: `SPEC-0440-SEC-003`.

Repository and Git input MUST bind repository identity and root, workspace, branch, remote where applicable, expected commit or tree state, operation, authorization, and approval. Repository content, hooks, filters, submodules, scripts, and configuration are untrusted executable or data inputs.

Repository writes MUST be serialized or isolated when concurrent mutation can conflict. Uncommitted Human work MUST be protected. Credentials MUST remain runtime-scoped and MUST NOT appear in commands, results, Events, logs, or Aggregate state.

Commit candidate success MUST include a verified commit hash and repository identity. Push candidate success MUST include authoritative remote confirmation of expected branch and commit. Local commit does not prove push. Protected-branch writes and force, reset-hard, rebase-shared, history rewrite, deletion, and remote mutation require heightened permission, explicit applicable Human approval, and audit.

Connection loss during push or other remote write MUST produce `Unknown` until remote state is inspected. Blind repetition is prohibited.

---

# 46. Build Security Boundary

Requirement ID: `SPEC-0440-SEC-004`.

Build and test Tools MUST treat project files, build scripts, generators, package metadata, and dependencies as untrusted executable content. Invocation MUST specify approved workspace, SDK or runtime requirements, package-source policy, network policy, process and resource limits, timeout, output bounds, expected Artifacts, and secret minimization.

Build execution SHOULD use an isolated workspace and restricted identity. Child processes MUST be tracked. Dependency sources and locks MUST be controlled according to policy. A zero exit code MUST NOT establish candidate success when required Artifacts, reports, hashes, or diagnostics are absent or invalid.

Build Artifacts are untrusted and MUST be integrity-checked and classified. Executable Artifacts MUST NOT be run merely because the Build Tool produced them.

---

# 47. Desktop and Application Security Boundary

Requirement ID: `SPEC-0440-SEC-005`.

Desktop automation MUST bind worker, interactive session, user identity, application and version, target document or solution, application-instance lease, permitted commands, screen and file scope, timeout, modal-dialog policy, and cleanup behavior.

Visual Studio automation MUST use a scoped solution and approved profile and extensions. It MUST protect unsaved Human work and MUST NOT force termination when loss is possible without explicit authority. Solution-load and design-time execution risks MUST be treated as process execution.

PowerPoint automation MUST enforce approved path, macro, protected-view, external-link, overwrite, and save-verification policy. Ambiguous save or close state MUST remain Unknown.

Screenshot capture MUST minimize target region, exclude unrelated windows where possible, enforce classification and retention, support redaction, and register a content hash. Image comparison MUST validate format, dimensions, size, parser isolation, memory, timeout, threshold policy, and difference-Artifact classification.

PowerPoint, Screenshot, Image Compare, Visual Studio, Build, Filesystem, and Git Tools MUST NOT invoke each other. Multi-Tool sequences require separate Workflow Steps and Executions.

---

# 48. Timeout Contract

Requirement ID: `SPEC-0440-POL-011`.

Timeout MAY govern discovery, inspection, validation, initialization, shutdown, health, resolution, dispatch, execution, result collection, normalization, cancellation, status inspection, and recovery. Each timeout MUST define owner, type, start, deadline, inactivity rule where applicable, grace period, cancellation action, policy version, and late-result behavior using an abstract clock.

Heartbeat or progress MAY inform inspection but MUST NOT silently extend a fixed deadline. Missing heartbeat MUST NOT alone prove failure. Timer expiry does not mutate Domain state; an explicit command with current version does.

---

# 49. Cancellation Contract

Cancellation support levels are Immediate, Cooperative, BestEffort, and Unsupported. Outcomes include CancelledBeforeDispatch, CancellationAccepted, CancellationConfirmed, CancellationUnsupported, CancellationTimedOut, ExternalStateUnknown, and AlreadyCompleted.

Cancellation intent MUST survive restart. Unsupported cancellation MUST remain visible. Partial output, Artifacts, external references, and side effects MUST be preserved. Force cancellation requires explicit permission and MUST NOT be represented as rollback. Human cancellation MUST NOT be overridden by AI or ordinary recovery.

Tool cancellation reports only Invocation cancellation observations. It MUST NOT accept or decide Execution cancellation completion.

---

# 50. Unknown and Recovery Contract

Requirement ID: `SPEC-0440-REC-001`.

Unknown MUST be recorded when submission, process or worker loss, transport failure, timeout, cancellation timeout, desktop ambiguity, incomplete logs, or unavailable authoritative target prevents determining required external outcome.

While Unknown:

* success and confirmed failure MUST NOT be reported
* Invocation, Dispatch, Tool, worker, target, and external-operation identities MUST be preserved
* side-effect and idempotency classifications MUST be preserved
* non-idempotent, conditionally idempotent, or Unknown work MUST NOT be redispatched blindly
* authoritative status or external-state inspection SHOULD be attempted
* contradictory and late evidence MUST be retained
* Execution MUST be able to observe uncertainty through result, query, or Event
* Human review MUST be requested when policy requires or evidence cannot resolve safety

Because `0340-ToolModel.md` defines no command that reopens a terminal `Unknown` Invocation, recovery MUST NOT rewrite it. Recovered evidence MUST be appended to reconciliation history and reported to Execution for its own recovery decision. If further external work is authorized, Execution MUST create or request a new Tool Invocation with a new identity after its policy proves safety.

---

# 51. Host Restart Recovery

Requirement ID: `SPEC-0440-REC-002`.

On startup, the Tool recovery coordinator MUST discover nonterminal Registrations and Invocations, acquire applicable ownership leases, and inspect authoritative Aggregate state, expected version, dispatch identity, operation reference, worker, lease, cancellation intent, timeout, raw-output and result records, inbox, outbox, and last transition.

State-specific Invocation behavior MUST be:

* `Ready`: preserve readiness and revalidate before dispatch
* `Dispatching`: locate an existing operation before any external dispatch
* `Running`: inspect adapter, worker, process, or authoritative target status
* `AwaitingResult`: resume collection or inspect operation state
* `AwaitingNormalization`: resume idempotent normalization from preserved evidence
* `Cancelling`: resume cancellation and external-state inspection

Registration recovery MUST resume only the durable lifecycle operation already selected or issue an explicit corrective command. Restart MUST NOT imply availability, failure, cancellation, safe retry, or operation absence.

---

# 52. Worker Loss and Late Result Recovery

Requirement ID: `SPEC-0440-REC-003`.

Worker disconnect, heartbeat staleness, or process disappearance MUST be recorded as an observation. The coordinator MUST query the operation or authoritative external target where possible and decide whether to continue waiting, record definitive result or failure, time out, cancel, or become Unknown.

A late result after timeout, cancellation, Unknown, supersession, archival, worker recovery, or replacement Attempt MUST be classified as identical, equivalent, stale, late-valid-evidence, or conflicting using Invocation, Dispatch, operation, result identity, content hash, capability version, timestamps, and current state.

Allowed reconciliation decisions are AcknowledgePrior, PreserveHistorical, ExposeAsEvidence, IgnoreAsStale, MarkConflict, RequestExternalVerification, RequestHumanReview, or RecommendCompensation. A late result MUST NOT rewrite terminal Invocation state or directly alter Execution acceptance.

---

# 53. Persistence and Transaction Boundary

Persistence MUST preserve all Aggregate-owned data, identities, versions, policy versions, immutable transitions, trust decisions, compatibility and health history, input hashes, dispatch and operation records, result normalization provenance, timeout, cancellation, external-state and reconciliation evidence, classification, correlation, and audit references.

One successful mutation transaction MUST normally include:

* complete updated Aggregate state
* Aggregate version increment
* transition or accepted observation record
* Domain Events
* required outbox records

Registration and Invocation transactions remain separate. External calls, worker calls, process operations, Artifact storage, and audit storage MUST NOT be assumed atomic with Aggregate persistence. Durable intent and stable identity MUST make partial failure recoverable.

Hard deletion is exceptional. Removal, archival, restricted access, or tombstone SHOULD preserve historical understandability. Retention and redaction MUST remain policy-driven and legal or project holds MUST be honored.

---

# 54. Outbox and Inbox

Every mutation producing an Integration Event MUST atomically persist authoritative state, source version, Domain Event, and outbox record. Publication failure MUST NOT roll back committed state. Publication retry MUST be idempotent.

Subscribers to Execution, approval, configuration, worker, package, and security Events MUST use a durable inbox or equivalent deduplication. Inbox handling MUST validate Event ID, schema, producer, project, classification, correlation, replay status, and authority before issuing a Tool command.

Duplicate delivery MUST NOT duplicate registration, trust decision, capability, worker association, dispatch, cancellation, timeout, terminal result, or audit effect. Inbox acknowledgement and resulting mutation SHOULD be atomic where repeated business effect would otherwise occur.

Events communicate facts and MUST NOT grant trust, permission, approval, dispatch, cancellation, recovery, or result-acceptance authority.

---

# 55. Queries

Baseline Registration queries are GetToolRegistration, GetToolLifecycleState, GetToolCapabilities, GetToolPermissions, GetToolTrust, GetToolHealth, GetToolCompatibility, GetAvailableTools, GetToolsByCapability, GetToolsByWorker, GetBlockedTools, GetUnavailableTools, GetDegradedTools, and GetToolHistory.

Baseline Invocation queries are GetToolInvocation, GetToolInvocationState, GetToolInvocationHistory, GetToolInvocationProgress, GetToolInvocationInput, GetToolInvocationResult, GetToolInvocationFailure, GetToolInvocationExternalState, GetToolInvocationsByExecution, GetToolInvocationsByTool, GetActiveToolInvocations, GetUnknownToolInvocations, GetTimedOutToolInvocations, and GetToolInvocationsByWorker.

Queries MUST NOT mutate state. Sensitive fields and every collection item MUST be authorized and classification-filtered. Collections MUST use stable ordering and bounded pagination. Eventually consistent results MUST report source position, freshness, and lag.

---

# 56. Query Contracts

## 56.1 GetToolRegistration

Requirement ID: `SPEC-0440-QRY-001`.

The result MAY include identities and versions, extension and package observations, lifecycle, capability and permission summaries, trust, health and freshness, compatibility, configuration reference, workers, capacity, history summary, classification, and source version. Authoritative current state SHOULD be transactionally current Aggregate state.

## 56.2 FindToolsByCapability

Requirement ID: `SPEC-0440-QRY-002`.

The query MUST support capability and version, project, platform, lifecycle, trust, compatibility, health, worker, classification, and pagination filters. It returns discovery candidates only. It MUST NOT represent catalog membership as authorization or a final resolution decision.

## 56.3 GetToolHistory

Requirement ID: `SPEC-0440-QRY-003`.

History MUST include prior and resulting lifecycle state or material observation, command or source, actor, reason, evidence reference, occurred time, Aggregate version, Event, correlation, and classification-safe summary. Trust history MUST identify supersession without exposing restricted evidence.

## 56.4 GetToolInvocation

Requirement ID: `SPEC-0440-QRY-004`.

The result MAY include Invocation, Execution and Attempt references, selected Tool and worker observations, state, version, capability, input summary, Dispatch and external-operation references, progress, timeout, cancellation, normalization, candidate result or failure, external-state, reconciliation, and freshness. It MUST label Tool Result as candidate output, not accepted Execution result.

## 56.5 GetToolInvocationHistory

Requirement ID: `SPEC-0440-QRY-005`.

History MUST include transitions, observations, duplicate and late-result decisions, actor or producer, source version, times, correlation, and protected evidence references. Raw secrets, unrestricted output, internal stack traces, and provider credentials MUST be excluded.

## 56.6 GetRecoverableToolInvocations

Requirement ID: `SPEC-0440-QRY-006`.

Operational queries MUST support state, deadline, owner, worker, Tool, project, resource, and bounded-age filters. Returned records are candidates and MUST NOT authorize mutation or redispatch without authoritative load, lease, and policy re-evaluation.

---

# 57. Read Models

Read models MAY include Tool Catalog, Registration Detail, Capability Matrix, Trust View, Compatibility View, Health and Freshness View, Worker Inventory, Capacity View, Invocation Detail, Active Invocation, Dispatch Recovery, Timeout, Cancellation, Unknown, Result and Failure, Audit Timeline, and Archived Invocation views.

Read models are derived and non-authoritative. They MUST preserve source identity and version, projection version, freshness, lag, classification, authorization, and detailed normative state. Stale health or catalog data MUST be visibly stale and MUST NOT drive dispatch without authoritative revalidation.

---

# 58. Tool Event Families

Registration Events are:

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

Invocation Events are:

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

Event names MUST describe past facts. Events MUST NOT grant authority or represent an accepted Execution result.

---

# 59. Event Envelope and Delivery

Every Tool Event MUST include Event ID, Event type and schema version, source Aggregate type and ID, source version, Tool ID, Tool Instance ID and Tool version where known, Registration or Invocation ID, Execution and Attempt references where applicable, Capability ID and version where applicable, worker and operation references where applicable, occurred time, actor or component, correlation, causation, classification, and minimized payload.

Events MUST be immutable, secret-free, ordered by source Aggregate version where ordering is required, and delivered under at-least-once assumptions unless separately strengthened. Consumers MUST deduplicate Event ID and validate schema, source, project, classification, and authority.

`ToolInvocationSucceeded` SHOULD identify candidate result, capability, Artifact and external references, external-state classification, and completion time. It MUST NOT state that Execution, Workflow Step, Workflow, or Task succeeded.

---

# 60. Security, Classification, Privacy, and Secrets

All Tool operations MUST enforce authenticated identity where required, project and resource scope, Tool and worker trust, capability permission, approval, classification, isolation, least privilege, safe errors, and immutable security observations.

Authority MUST be re-evaluated immediately before dispatch and after material input, target, branch, Tool, package, worker, trust, compatibility, configuration, policy, or classification change. Authorization denial is not transient Tool failure.

Classification MUST propagate to descriptors where sensitive, input snapshots, dispatch, worker requests, progress, raw-output and Artifact references, normalized results, failures, Events, read models, audit, and logs. Derived information MUST remain at least as restrictive as material sources unless governed reclassification occurs.

Tool records SHOULD minimize source content, full command output, screenshots, desktop content, environment, personal data, and provider diagnostics. Large or sensitive content SHOULD use classified Artifact references.

Plaintext passwords, tokens, API keys, private keys, credentials, and secret environment values MUST NOT appear in Registration, Invocation, commands after boundary resolution, Events, read models, logs, candidate results, failures, or ordinary Artifacts. Scoped Secret References and purpose MAY be stored. Adapters MAY resolve values only at runtime under authorization and MUST prevent persistence, return, or telemetry leakage.

---

# 61. Human Authority and Audit

Human authority is final. AI MAY recommend Tool registration, selection, trust review, isolation, cancellation, recovery, or result interpretation. AI MUST NOT grant trust or permission, approve protected action, broaden scope, lower classification, override Human cancellation, force Unknown to success or failure, or accept an Execution result.

Audit is mandatory for Tool installation or registration where governed, trust grant or revocation, block or unblock, permission increase, security-sensitive compatibility override, protected branch or destructive invocation, privileged process, secret access, remote worker use, desktop automation, external disclosure, force cancellation, Unknown resolution, manual result override, removal, migration, and rollback.

Audit MUST identify actor, action, target, purpose, authorization and approval, before and after state summaries, Tool, extension, worker and operation identities, policy version, evidence, time, correlation, classification, and result. Audit is separate from logs and MUST be integrity-protected. A mandatory audit write failure MUST block the privileged operation when policy requires.

---

# 62. Observability and Backpressure

Operations SHOULD record Registration, Invocation, Tool, extension, capability, worker, Dispatch, external operation, command, state, expected and actual version, duration, result category, timeout, cancellation, lease, queue, resource observation, correlation, causation, and classification-safe diagnostics.

Metrics MAY include discovery, validation, registration, availability, degradation, health staleness, resolution outcome, dispatch, success, failure, timeout, cancellation, Unknown, late result, duplicate dispatch, version conflict, lease loss, worker loss, normalization failure, queue depth, and latency.

Metric labels MUST avoid secrets, raw paths, uncontrolled Invocation identity, and sensitive high cardinality. Logs and metrics are non-authoritative. Observability failure MUST NOT change Domain outcome or justify availability, success, failure, or retry.

Discovery, health, dispatch, output, progress, recovery, and worker queues MUST be bounded. Overload MUST produce explicit Defer, QueueFull, RateLimited, or ResourceExhausted behavior with retry-after observation where available. Unbounded output buffering and progress history are prohibited unless explicitly justified.

---

# 63. Error Model

Baseline errors include:

* ToolNotFound
* ToolRegistrationConflict
* ToolVersionConflict
* InvalidToolTransition
* ToolInvalid
* ToolBlocked
* ToolUnavailable
* ToolDegradedNotAllowed
* ToolTrustInsufficient
* ToolCompatibilityFailure
* ToolHealthStale
* CapabilityNotFound
* CapabilityVersionMismatch
* CapabilityAmbiguous
* ToolPermissionDenied
* ToolApprovalRequired
* ToolIsolationUnavailable
* ToolCapacityExceeded
* ToolWorkerUnavailable
* ToolWorkerUntrusted
* ToolLeaseConflict
* ToolInvocationNotFound
* ToolInvocationVersionConflict
* ToolInvocationAlreadyTerminal
* ToolInvocationInvalidState
* ToolInvocationIdempotencyConflict
* ToolInvocationDispatchConflict
* ToolInvocationTimeout
* ToolInvocationCancellationFailed
* ToolInvocationResultInvalid
* ToolInvocationExternalStateUnknown
* ToolAuthorizationDenied
* ToolClassificationViolation
* ToolPersistenceUnavailable
* ToolInternalFailure

Errors MUST have stable semantic code, category, safe message, retryability, target identity, expected and actual version where safe, correlation, classification, and protected detail reference. Adapter, process, worker, MCP, COM, protocol, SDK, storage, and operating-system exceptions MUST be normalized and MUST NOT leak credentials, unrestricted paths, raw output, or stack traces.

---

# 64. Acceptance Criteria

The implementation MUST satisfy:

1. Discovery creates no trust, registration, availability, or execution authority.
2. Every registration command in Sections 21-23 has a stable `SPEC-0440` requirement ID and enforces its state and version contract.
3. Every invocation command in Sections 27-30 has a stable `SPEC-0440` requirement ID and enforces its state and version contract.
4. Registration and Invocation are separate authoritative Aggregates.
5. Capability contracts are provider-neutral, versioned, side-effect-explicit, idempotency-explicit, and permission-explicit.
6. Registration does not imply availability and availability does not imply per-invocation authorization.
7. Trust, health, compatibility, worker trust, and permission remain distinct.
8. Resolution excludes blocked, invalid, unavailable, incompatible, stale-health, and unauthorized candidates according to policy.
9. Dispatch intent and unique identity are durable before external work.
10. Duplicate dispatch does not knowingly create a duplicate external effect.
11. Input is immutable after dispatch and secret-free in persistence.
12. Progress does not prove completion or extend deadline silently.
13. Tool output is untrusted, bounded, normalized, and classified.
14. `Succeeded` contains a candidate Tool Result only.
15. Tool never accepts an Execution result or mutates Execution, Workflow, Workflow Step, or Task.
16. Timeout and cancellation remain distinct from failure and do not imply rollback.
17. Unknown preserves identities and blocks unsafe redispatch.
18. Late and duplicate results are reconciled without rewriting terminal state.
19. Worker or process loss does not imply operation failure.
20. Restart recovery inspects persisted identity before dispatch or outcome classification.
21. Untrusted Tool cannot run in-process.
22. Exact granted permission and isolation are enforced at the adapter boundary.
23. MCP metadata and output pass ordinary Tool validation and normalization.
24. Filesystem, Git, Build, and desktop boundaries enforce Sections 44-47.
25. Every successful mutation increments version and atomically persists Events and outbox.
26. Inbox replay is idempotent.
27. Lease loss fences new stale-owner action without claiming external work stopped.
28. Classification is preserved and secret values are excluded.
29. Privileged actions, trust decisions, and Unknown handling are audited.
30. Removal and archival preserve historical identity and interpretation.

---

# 65. Core Acceptance Scenarios

## 65.1 Discovery Through Availability

Given a safely discovered Tool descriptor with no prior trust
When inspection and validation establish integrity and compatibility
Then the Tool becomes `AwaitingTrust`
And it cannot initialize or resolve
When an authorized trust decision and registration are recorded
And initialization and health evidence pass
Then an explicit command may mark it `Available`.

## 65.2 Revoked Trust

Given an `Available` Tool
When an authorized trust revocation is recorded
Then the Tool becomes `Blocked`
And new resolution and dispatch are denied
And active Invocations remain separately identifiable for cancellation or recovery.

## 65.3 Successful Invocation

Given an authorized current resolution and immutable valid input
When one Invocation is created, validated, marked Ready, and dispatched
And the external output is normalized into a valid candidate result
Then the Invocation becomes `Succeeded`
And `ToolInvocationSucceeded` is persisted with the outbox
And no Execution, Workflow, or Task state changes inside Tool.

## 65.4 Duplicate Dispatch After Response Loss

Given durable `Dispatching` state and a dispatch identity
And the adapter response was lost
When recovery inspects status using the same identity
Then the existing operation is attached or Unknown is recorded
And a second non-idempotent operation is not knowingly created.

## 65.5 Timeout of Git Push

Given a Running non-idempotent push Invocation
When the network response is lost at deadline
Then timeout evidence is recorded
And the Invocation becomes `Unknown` when remote outcome is uncertain
And remote branch inspection is required before any new push.

## 65.6 Cancellation Unsupported

Given a Running Invocation whose capability declares Unsupported cancellation
When authorized cancellation is requested
Then durable cancellation intent and unsupported outcome are visible
And the Host waits, inspects, times out, or becomes Unknown according to policy
And cancellation is not reported as rollback.

## 65.7 Late Result

Given an Invocation terminally `TimedOut` and a replacement Attempt exists
When a late candidate success arrives
Then the result is preserved and classified through reconciliation
And terminal Invocation state is not rewritten
And Execution receives evidence through its own authorized boundary without Tool accepting an Execution result.

## 65.8 Worker Disconnect

Given a remote Running Invocation with worker operation identity
When the worker disconnects
Then disconnection is recorded as an observation
And status inspection is attempted where possible
And disconnect alone produces neither success, failure, nor safe retry.

## 65.9 Desktop Save Uncertainty

Given a PowerPoint save Invocation under an exclusive session lease
When the application becomes unresponsive after the save request
Then file and application state are inspected
And ambiguous save state becomes `Unknown`
And force termination or overwrite retry requires applicable authority.

## 65.10 MCP Permission Mismatch

Given an MCP server advertises a Tool whose metadata understates network or write side effects
When normalization cannot map the advertisement safely
Then registration or invocation is rejected or conservatively classified
And MCP does not bypass Tool Host permission policy.

---

# 66. Domain and Transition Test Requirements

Domain tests MUST cover both Aggregate identities and versions, every Registration and Invocation state, every allowed and invalid transition, Aggregate separation, immutable history, capability descriptor and version rules, trust, health freshness, compatibility, availability, worker association, one terminal Invocation outcome, immutable input, timeout, cancellation, Unknown, supersession, archival, duplicate and late-result reconciliation, and prohibition of Execution result acceptance.

Transition matrix tests MUST positively or negatively assert every source-target pair. Command coverage tests MUST include all 22 Registration commands in Sections 21-23 and all 18 Invocation commands in Sections 27-30.

---

# 67. Application Service and Port Test Requirements

Application Service tests MUST cover authorization before mutation, expected version, policy evaluation, Aggregate load and save, outbox atomicity, external call after durable intent, partial external failure, status lookup before redispatch, cancellation propagation, audit, correlation, and normalized errors.

Port contract tests MUST cover provider-type isolation, identity preservation, timeout, cancellation levels, dispatch idempotency, conflicting payload, lost response, status lookup, progress bounds, output bounds, malformed output, secret redaction, external-state Unknown, worker authentication, replay protection, Artifact integrity, and adapter crash.

MCP contract tests MUST cover malicious descriptor, schema incompatibility, permission and side-effect mapping, endpoint trust, project scope, cancellation, timeout, rate limit, malformed response, secret request, and Unknown transport result.

---

# 68. Persistence, Event, Concurrency, and Lease Tests

Persistence tests MUST cover full round trip for both Aggregates, all states, identities and versions, capabilities, permissions, trust and supersession, compatibility, health and freshness, worker associations, input snapshot, Dispatch Record, external operation, progress retention, raw-output reference, normalization provenance, result, failure, timeout, cancellation, Unknown, late evidence, transition history, removal, archival, corrupted and unsupported versions, rollback, and version conflict.

Event tests MUST cover envelopes, source-version order, payload minimization, candidate-result wording, secret exclusion, outbox atomicity, publication retry, inbox deduplication, replay, stale Event, classification denial, and the rule that Events grant no authority.

Concurrency tests MUST cover duplicate discovery and registration, health observation races, block versus initialize, remove versus resolution, capability disable versus dispatch, duplicate dispatch, conflicting operation attachment, timeout versus result, cancellation versus result, two terminal results, worker disconnect versus completion, late result versus archival, lease renewal conflict, fenced stale owner, and two exclusive desktop or repository writers.

Tests MUST prove one business effect where required without claiming exactly-once transport delivery.

---

# 69. Recovery and Security Test Requirements

Recovery tests MUST cover restart in every nonterminal Registration and Invocation state, graceful and ungraceful Host shutdown, commit before Event publication, dispatch before response persistence, missing operation reference, orphan operation, process crash, worker loss, stale heartbeat, result transport loss, normalization restart, cancellation timeout, Unknown persistence, late result, Tool blocking or removal during active Invocation, worker reassociation, and health recovery.

Fault-injection tests SHOULD exercise failure before and after each local persistence, lease, process, worker, Artifact, and external Port boundary.

Security tests MUST cover untrusted in-process denial, invalid package and signature, trust revocation, unauthorized capability, expired approval, cross-project and repository access, path traversal, symlink escape, command injection, executable substitution, environment leakage, unauthorized network destination, protected branch action, force Git action, destructive file action, malicious build script, Artifact poisoning, desktop session crossing, screenshot leakage, secret-bearing input and output, forged worker, replay, MCP malicious metadata, Unknown forced-success denial, and mandatory audit failure.

Architecture tests MUST verify Tool Domain and Application contracts have no concrete SDK, process, COM, MCP, storage, Event Bus, UI, or transport dependency; Tools do not depend on other Tools; Registration and Invocation remain separate; Tool cannot mutate or accept results for Execution, Workflow, Workflow Step, or Task; and provider-neutral Capability remains the inner contract.

---

# 70. Query, Read Model, and Performance Tests

Query tests MUST cover authorization and classification filtering, not found, removed and archived access, stable ordering, pagination, freshness, stale health, projection lag, candidate-result labeling, and recovery-candidate non-authority.

Performance and load tests SHOULD cover incremental discovery, capability catalog rebuild, health fan-out, resolution latency, bounded progress and output, dispatch backpressure, worker capacity, repository and desktop lease contention, recovery scans, outbox backlog, inbox replay, and read-model lag. Exact objectives belong to Configuration or measured baselines.

---

# 71. Compatibility Requirements

Compatibility applies to Registration and Invocation state meaning, transitions, commands, capability contracts, side-effect and idempotency classes, permission meaning, trust, health, compatibility dimensions, worker and dispatch identity, cancellation support, normalized results and failures, external-state classifications, Event schemas, error codes, query semantics, and policy decisions.

Changed semantic meaning is breaking. Additive fields MUST be ignorable only where the contract designates them optional. Required unknown fields MUST fail validation. Consumers MUST tolerate duplicate Events and compatible newer schema versions according to Event policy.

Tool, extension, capability, configuration, protocol, worker, external-application, Artifact-format, and data versions MUST remain distinct. Active Invocations retain the exact versions used. Downgrade or rollback MUST NOT reinterpret historical semantics or weaken permissions.

---

# 72. Migration Requirements

Migration MUST preserve:

* Registration, Tool, Tool Instance, extension, package, worker, Invocation, Dispatch, Execution, Attempt, and external-operation identities
* Registration and Invocation states and original semantic meaning
* Aggregate versions and immutable transition histories
* capability versions, contracts, side effects, idempotency, and permissions
* trust decisions, compatibility records, health observations, configuration references, and worker associations
* immutable input snapshots and hashes
* dispatch, progress, timeout, cancellation, normalization, result, failure, external-state, and late-evidence records
* Event, outbox, inbox, correlation, classification, Artifact, and audit references

Migration MUST detect duplicate registration identity, conflicting capability semantics, invalid state pairs, multiple terminal outcomes, missing dispatch identity, missing required external-operation evidence, incompatible policy versions, corrupt classification, and unsupported versions. Ambiguous historical state MUST be retained as explicit Unknown or migration exception; it MUST NOT be guessed.

Migration MUST be versioned, repeatable or safely resumable, validated before activation, and preserve rollback and deduplication safety. In-flight migration requires restart, dispatch-reconciliation, worker-loss, and late-result tests.

---

# 73. Initial Implementation Baseline

The initial implementation SHOULD provide both Aggregates, all normative states and commands, capability descriptors, trust, compatibility, health and freshness, availability and resolution policies, Application Services, Repositories and provider-neutral Ports, local and remote operation coordination, MCP normalization, process isolation, permission enforcement, dispatch idempotency, leases for exclusive resources, timeout, cancellation, Unknown, recovery, queries, read models, Events, outbox, inbox, security, audit, observability, migration, and required tests.

Initial adapter coverage SHOULD include Git, Build, Filesystem, and Image Compare. Visual Studio, PowerPoint, Screenshot, remote worker, and MCP-backed adapters MAY be added when their platform, trust, isolation, and contract tests pass.

---

# 74. Downstream Traceability

This document will be referenced by:

* Tool API Specification
* Tool Registration and Tool Invocation implementations
* Tool Host Application Services and recovery coordinators
* capability catalog and resolution implementation
* local process, remote worker, desktop, MCP, Git, Build, Filesystem, Screenshot, and Image Compare adapters
* Tool Repository, read-model, lease, outbox, and inbox implementations
* Execution Tool Invocation Port implementation
* security, audit, migration, compatibility, and acceptance tests
* operations monitoring and recovery procedures

---

# 75. References

* `AGENTS.md`
* `Agent09_Custom_GPT_Handoff.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/04-Specification/0420-WorkflowSpecification.md`
* `docs/04-Specification/0430-ExecutionSpecification.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`

---

# 76. Final Principle

The Tool Host is the controlled boundary between capability-driven Agent09 execution and concrete external work.

Its implementation MUST remain:

* registration- and invocation-separated
* capability-driven and provider-neutral
* identity-stable, versioned, and concurrency-safe
* explicit about trust, health, compatibility, permission, and isolation
* idempotently dispatched and recoverable
* timeout- and cancellation-aware
* explicit about Unknown external state
* secure across process, filesystem, repository, Build, desktop, worker, and MCP boundaries
* classification-safe, secret-free, auditable, and observable
* unable to invoke another Tool directly
* unable to mutate Execution, Workflow, Workflow Step, or Task
* unable to accept an Execution result
* unable to turn candidate Tool output into authoritative engineering success
