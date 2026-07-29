# 0200-ArchitectureOverview.md

---

# Document Metadata

| Field | Value |
| --- | --- |
| Document | Architecture Overview |
| Document ID | ARC-0200 |
| Version | 1.0.0 |
| Status | Draft |
| Owner | Agent09 Architecture Team |
| Depends On | [Vision](../01-vision/0001-Vision.md), Architecture documents [0210](0210-SystemContext.md)-[0290](0290-SecurityArchitecture.md) |
| Last Updated | 2026-07-30 |

---

# 1. Purpose

This document provides the entry point to the established Agent09 architecture. It summarizes the system boundary, components, interactions, state ownership, layers, data, deployment, extension, and security principles defined by the detailed Architecture documents.

This overview is not an independent source of detailed requirements. The documents [0210-SystemContext.md](0210-SystemContext.md) through [0290-SecurityArchitecture.md](0290-SecurityArchitecture.md) remain authoritative for their respective subjects. The [Domain Overview](../03-Domain/0300-DomainOverview.md) defines Domain meaning and invariants, and the [Specification Overview](../04-Specification/0400-SpecificationOverview.md) defines implementation-ready behavioral contracts.

# 2. Architectural Intent

Agent09 is an engineering orchestration platform that converts Human intent into controlled, observable, reviewable, recoverable, and verifiable engineering work. Tasks organize intent; Context prepares information; Reasoning uses AI; Planning proposes work; Workflow coordinates approved work; Execution manages attempts; Tools perform concrete external operations; Memory retains bounded working context; and Knowledge preserves governed engineering assets.

The architecture optimizes for:

* Human authority and review.
* Local First operation and privacy.
* explicit ownership and state transitions.
* separation of planning, coordination, execution, and external side effects.
* provider and technology replaceability.
* failure isolation, recovery, and external-state verification.
* provenance, correlation, auditability, and durable engineering knowledge.
* incremental extension without weakening Core boundaries.

# 3. System Boundary

Agent09 owns coordination, policy enforcement, Agent09 state, and traceability. Its system-of-interest includes the Agent09 Host and the Task Manager, Context Manager, Reasoning Engine, Planner, Workflow Engine, Execution Engine, Tool Host, Memory Manager, Knowledge Manager, Event Bus, Configuration, and Logging capabilities.

Humans and external systems remain outside the system boundary. External systems include Local and Frontier AI runtimes, Git and GitHub, build systems, Visual Studio, PowerPoint, screenshot and image-comparison services, MCP systems, filesystems, operating-system services, storage engines, and secret providers. Agent09 accesses them through provider-neutral ports, adapters, and Tools; external SDK models do not become Core models.

The Human defines intent, grants scoped approval, reviews results, redirects or cancels work, and retains final authority. Mandatory security policy may reject an unsafe Human request, but no AI model, Tool, Workflow, or extension may manufacture or override Human approval.

See [0210-SystemContext.md](0210-SystemContext.md).

# 4. Component Model

| Component | Primary responsibility | Does not own |
| --- | --- | --- |
| Agent09 Host | Runtime composition, startup, readiness, and shutdown | Domain or Workflow policy |
| Task Manager | Task identity, intent, hierarchy, priority, state, and cancellation intent | AI reasoning, plans, or execution |
| Context Manager | Bounded, classified, provenance-preserving Context Packages | Provider selection or model invocation |
| Reasoning Engine | Provider routing, model invocation, validation, retry, and escalation | Tasks, final plans, approvals, or Tools |
| Planner | Versioned, capability-oriented Execution Plans, risks, dependencies, and approval requirements | Concrete Tool selection or execution |
| Workflow Engine | Approved-plan coordination, Step readiness, dependencies, scheduling, progress, recovery, and completion | Execution Attempts or Tool operations |
| Execution Engine | Executions, Attempts, runtime policy, timeout, cancellation, retry, and accepted results | Workflow state or Tool registration |
| Tool Host | Tool discovery, registration, trust, health, capability resolution, lifecycle, and Tool Invocation | Workflow coordination or Task state |
| Memory Manager | Scoped, bounded, expiring working context | Authoritative Knowledge or Core state |
| Knowledge Manager | Provenance-preserving, versioned, approved durable Knowledge | Source-document authority or raw AI authority |
| Event Bus | Event publication, routing, delivery, retry, and dead-letter handling | Event meaning or component state |
| Configuration | Validated settings snapshots and secret references | Secret values in ordinary configuration |
| Logging | Structured logs, traces, metrics, diagnostics, and audit integration | Authoritative Domain history |

Each component owns only its declared state and collaborates through public contracts. Commands request action from an owner, Queries retrieve information without mutation, Results complete direct requests, and Events announce facts without transferring ownership or granting permission.

See [0220-ComponentModel.md](0220-ComponentModel.md).

# 5. Primary Flow

```text
Human Intent
    |
    v
Task -> Context Package -> Validated Reasoning Result -> Execution Plan
                                                        |
                                                        v
                                                  Scoped Approval
                                                        |
                                                        v
Workflow -> Workflow Step -> Execution -> Execution Attempt
                                            |
                                            v
                                      Tool Invocation
                                            |
                                            v
                                  Tool / External System
                                            |
                                            v
                                  Result and Evidence
                                            |
                         +------------------+------------------+
                         v                                     v
                       Memory                         Knowledge Candidate
                         |                                     |
                         +------------------+------------------+
                                            v
                                       Human Review
```

Not every request traverses the complete flow. Read-only queries and reasoning-only work may stop earlier. Privileged or side-effecting work follows the relevant planning, approval, execution, and verification boundaries.

The main control rules are:

* Context is prepared and classified before contextual reasoning.
* The Reasoning Engine is the exclusive AI-provider boundary.
* Local AI is selected by default; Frontier AI is an explicit escalation path.
* The Planner references capabilities, not concrete Tool implementations.
* Only an approved Plan version may instantiate a Workflow.
* The Workflow Engine decides order and Step acceptance but does not invoke Tools.
* The Execution Engine manages each Step's Attempts and runtime policy but does not mutate Workflow state.
* The Tool Host resolves a capability and owns each concrete Tool Invocation.
* Tools do not call one another and do not mutate Workflow or Task state.
* Failures and evidence propagate upward; approved control and recovery commands propagate through owners.
* Cancellation, timeout, rejection, failure, and unknown external state remain distinct.

See [0230-InteractionModel.md](0230-InteractionModel.md), [ADR-0001](../07-ADR/ADR-0001.md), and [ADR-0002](../07-ADR/ADR-0002.md).

# 6. State and Consistency

State is explicit, versioned where mutable, and changed only by its owner. Critical state cannot be inferred solely from logs, process presence, unstructured Tool output, or AI descriptions. Transitions validate current state, trigger, guards, target state, effects, and persistence requirements, and preserve immutable history with actor, time, correlation, causation, approval, and error references.

The principal ownership chain is:

| State | Owner |
| --- | --- |
| Task | Task Manager |
| Context Package | Context Manager |
| Reasoning Operation, Model Invocation, Escalation | Reasoning Engine |
| Execution Plan | Planner |
| Approval | Approval authority or service |
| Workflow and Workflow Step | Workflow Engine |
| Execution and Execution Attempt | Execution Engine |
| Tool registration and Tool Invocation | Tool Host |
| Memory | Memory Manager |
| Knowledge | Knowledge Manager |

Retries create new Attempts and preserve prior outcomes. Approved Plans and prepared Context Packages are immutable. Material replanning creates a new Plan version. Optimistic concurrency rejects stale mutation. Cross-component consistency uses Commands, Events, version checks, idempotency, outbox or equivalent patterns where required, and compensation rather than assuming a distributed transaction.

An external timeout or lost connection does not prove success or failure. Non-idempotent work in unknown external state is verified before retry, and may require suspension or Human review.

See [0240-StateModel.md](0240-StateModel.md).

# 7. Layer Architecture

Agent09 separates Presentation, Hosting, Application, Domain, Infrastructure, and Integration and Tool concerns around inward-owned ports and contracts.

* **Presentation** maps Human or client interaction to Application Commands and Queries and presents progress, approvals, results, and failures.
* **Hosting** is the composition root for process lifecycle, concrete registration, environment selection, startup, readiness, and shutdown.
* **Application** coordinates use cases, components, authorization, transactions, reasoning, planning, Workflow, and Execution through abstractions.
* **Domain** defines entities, values, aggregates, state, invariants, policies, errors, and events without frameworks or external systems.
* **Ports and contracts** express provider-neutral capabilities required by inner layers, including persistence, AI, Tool, event, filesystem, process, clock, and secret abstractions.
* **Infrastructure** implements storage, configuration, event transport, logging, indexing, caching, clocks, secrets, processes, migrations, and other technical capabilities.
* **Integration and Tool** adapters isolate concrete providers, protocols, SDKs, platforms, and external engineering systems.

Compile-time dependencies point inward. Runtime calls may travel outward through an inner-owned port and return as normalized results. Domain logic is testable without network, filesystem, database, model, Tool, desktop application, or environment configuration. Presentation never invokes Tools or storage implementations directly; Tools never sequence other Tools; concrete provider and SDK types remain outside inner boundaries.

See [0250-LayerArchitecture.md](0250-LayerArchitecture.md).

# 8. Data Architecture

Each authoritative data object has one owner. Other components may reference, query, cache, project, or subscribe to that data, but cannot create competing authority. Current state and immutable history are distinct, and derived indexes, embeddings, summaries, caches, dashboards, and projections remain rebuildable and non-authoritative.

Data is classified before storage, logging, Context inclusion, Tool access, Event publication, API return, or external disclosure. Provenance records source identity, version, location, classification, transformations, and relevant Human review. Large output is represented by stable Artifact references with producer, classification, retention, and integrity metadata.

Memory is bounded, scoped, expiring, and non-authoritative. Knowledge is durable, versioned, provenance-preserving, explicitly authoritative, and governed through candidate validation and approval. Memory, raw model output, Tool output, logs, indexes, and generated summaries do not silently become Knowledge or replace authoritative documents.

Strong consistency applies within owner boundaries where security or invariants require it. Eventual consistency is acceptable for rebuildable projections and indexes. Retention, deletion, backup, restore, and migrations preserve classification, ownership, provenance, and recoverability.

See [0260-DataArchitecture.md](0260-DataArchitecture.md).

# 9. Deployment Architecture

The default topology is Local First and operationally simple: one Agent09 Host, local storage, a local Event Bus, a separate local AI runtime where practical, and local or isolated Tool processes. Logical components do not require separate services. Process or host separation is introduced deliberately for platform compatibility, crash or resource isolation, privilege boundaries, untrusted code, GPU workloads, remote execution, or demonstrated scaling needs.

Windows-specific desktop automation may run in a trusted Windows Tool Worker while the primary Host runs elsewhere. Remote workers and optional external services use authenticated, authorized, versioned, encrypted, correlated contracts. Moving a component does not change state ownership.

The deployment preserves durable Task, Workflow, Execution, approval, escalation, Knowledge, and audit state before claiming restart recovery. Startup validates configuration, secrets, storage, migrations, security services, providers, Tools, and recoverable state before readiness. Shutdown stops new work, persists state, handles active operations, flushes events and audit, and disposes dependencies in order. Forced interruption may leave external operations unknown and therefore subject to inspection rather than blind retry.

Local storage and minimal inbound exposure are defaults. Frontier providers, GitHub, remote MCP, remote workers, registries, and external observability cross explicit network and trust boundaries. Distribution, durable messaging, and horizontal scaling are added only when required and must preserve leases, idempotency, ownership, and recovery semantics.

See [0270-DeploymentArchitecture.md](0270-DeploymentArchitecture.md).

# 10. Extension Architecture

Extensions implement stable contracts at explicit host boundaries. Supported categories include Tools, AI providers, Context sources, storage and indexes, Memory and Knowledge adapters, Event subscribers, Workflow templates, planning policies, presentations, authentication, observability, configuration sources, MCP integrations, artifact processors, and remote workers.

An extension declares stable identity, versions, capabilities, permissions, deployment requirements, configuration schema, trust requirements, side effects, timeout, cancellation, idempotency, health, and compatibility. Capability is not permission. Discovery is not registration, registration is not availability, and a signature is not unrestricted trust.

Extensions do not own or directly mutate Core state. They receive only scoped data required for an operation, use provider-neutral inputs and outputs, expose structured failures, preserve correlation, and remain replaceable. Their output is untrusted until normalized and validated. Untrusted extensions do not run in the primary process; isolation strength follows trust, privilege, resource, platform, and data sensitivity. Historical records remain intelligible after upgrade, rollback, deactivation, or removal.

See [0280-ExtensionArchitecture.md](0280-ExtensionArchitecture.md).

# 11. Security Architecture

Security is deny-by-default, least-privilege, layered, and fail-closed when authority or security state is uncertain. Identity is authenticated before authorization. Authorization is scoped by actor, project, repository, Task, Workflow, capability, Tool, path, branch, provider, classification, purpose, time, environment, and trust. Approval is explicit, auditable, bounded to the current action and Plan version, and invalidated by material scope, provider, disclosure, target, trust, or policy changes.

All Human input is validated as data; all AI output, Tool output, repository content, MCP content, external events, and provider responses are untrusted. Model-generated instructions cannot grant permission, execute directly, or bypass planning, approval, Execution, and Tool boundaries.

Secrets remain in approved secret providers and ordinary records contain references only. Secrets are excluded from prompts, Context Packages, Memory, Knowledge, Events, logs, Tool results, and repository files. Data minimization, classification inheritance, redaction, approved filesystem roots, bounded process execution, restricted network destinations, Tool isolation, extension trust, protected-branch controls, integrity checks, and supply-chain validation protect engineering assets.

Frontier use crosses an external disclosure boundary. It requires an eligible escalation, an approved provider and purpose, a minimized provider-specific Disclosure Package, required Human approval, secret removal, validation of the response, provenance, and audit. Frontier adapters cannot independently browse project data.

Audit records are separate from ordinary logs and cover approvals, privileged operations, Frontier disclosure, protected branches, trust and permission changes, Knowledge capture, and security-sensitive administration. Mandatory audit failure may block privileged work.

See [0290-SecurityArchitecture.md](0290-SecurityArchitecture.md).

# 12. Cross-Cutting Invariants

The following invariants apply across the architecture:

1. Human authority is final, subject to mandatory security constraints.
2. Local AI and local data handling are the default.
3. Frontier AI is governed escalation, never implicit fallback.
4. AI and external output remain untrusted until validated.
5. Every authoritative state has one owner.
6. Planning, Workflow coordination, Execution management, and Tool Invocation remain distinct.
7. Agents and providers do not invoke Tools directly.
8. Tools do not call other Tools or mutate Task, Workflow, or Execution state.
9. Events communicate facts but do not request work, transfer ownership, or grant authority.
10. State, failures, cancellation, timeout, rejection, and external uncertainty are explicit.
11. Retry preserves history and is bounded, policy-controlled, and idempotency-aware.
12. Memory is non-authoritative and does not become Knowledge automatically.
13. Knowledge preserves provenance, authority, classification, version, and supersession.
14. Secrets remain outside ordinary data flows.
15. Provider-specific and technology-specific types remain behind ports and adapters.
16. Documentation remains authoritative over derived summaries, indexes, and implementation convenience.

# 13. Boundaries of This Overview

This overview does not define exact classes, namespaces, APIs, payloads, schemas, database or messaging products, framework choices, retry counts, timeouts, prompt templates, user-interface design, deployment manifests, or concrete security products. Those details belong to the applicable Domain, Specification, API, Development, Deployment, Security, or ADR documents.

When this overview omits detail or appears ambiguous, consult the owning detailed document. A change to an established boundary must update the authoritative source and, when it records a significant decision or tradeoff, the related ADR.

# 14. Traceability

| Concern | Authoritative detail |
| --- | --- |
| Vision and principles | [0001-Vision.md](../01-vision/0001-Vision.md) |
| System and external boundaries | [0210-SystemContext.md](0210-SystemContext.md) |
| Components and ownership | [0220-ComponentModel.md](0220-ComponentModel.md) |
| Commands, Queries, Results, Events, and flows | [0230-InteractionModel.md](0230-InteractionModel.md) |
| State ownership and transition principles | [0240-StateModel.md](0240-StateModel.md) |
| Layers, ports, adapters, and dependency direction | [0250-LayerArchitecture.md](0250-LayerArchitecture.md) |
| Data ownership, provenance, lifecycle, and consistency | [0260-DataArchitecture.md](0260-DataArchitecture.md) |
| Topology, process boundaries, recovery, and scaling | [0270-DeploymentArchitecture.md](0270-DeploymentArchitecture.md) |
| Extension contracts, trust, lifecycle, and compatibility | [0280-ExtensionArchitecture.md](0280-ExtensionArchitecture.md) |
| Trust boundaries, controls, disclosure, and audit | [0290-SecurityArchitecture.md](0290-SecurityArchitecture.md) |
| Domain concepts and invariants | [0300-DomainOverview.md](../03-Domain/0300-DomainOverview.md) |
| Implementation-ready contract conventions | [0400-SpecificationOverview.md](../04-Specification/0400-SpecificationOverview.md) |

Related Draft rationale records:

* [ADR-0001](../07-ADR/ADR-0001.md) proposes a retrospective rationale for Local First and governed Frontier escalation.
* [ADR-0002](../07-ADR/ADR-0002.md) proposes a retrospective rationale for Workflow, Execution, and Tool Invocation separation.

These ADRs are non-normative while their status remains `Draft`.
