# Glossary

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Glossary |
| Document ID | GOV-0040 |
| Version | 1.0.0 |
| Status | Draft |
| Owner | Agent09 Maintainers |
| Authority | Cross-document terminology index |
| Depends On | `docs/01-vision/0001-Vision.md`, `docs/03-Domain/0300-DomainOverview.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This glossary provides concise cross-document meanings for Agent09 terms. Detailed Domain documents remain authoritative for invariants, fields, states, and transitions. If a concise definition here conflicts with a detailed canonical Domain definition, the detailed definition controls and this glossary must be corrected.

## 2. Documentation and Governance Terms

| Term | Definition |
| --- | --- |
| Approval | An explicit Human or authorized policy decision permitting a defined action and scope. Approval is never inferred. |
| Approved | A document status showing an authorized Human explicitly accepted a specific version and scope. |
| Architecture | The layer defining system boundaries, components, ownership, interactions, layers, data, deployment, extension, and security structure. |
| Authored | Content has been written. It says nothing by itself about review, approval, implementation, or release. |
| Canonical Document | The designated repository source for a concept or document role. Duplicates and historical copies are non-canonical. |
| Complete | The stated deliverable and verification scope have been satisfied. Completion does not imply approval. |
| Document Owner | The role responsible for maintaining content and coordinating review; ownership alone does not imply approval authority. |
| Draft | A document under definition and not formally approved. |
| Governance | Rules controlling authority, documentation, naming, versioning, and engineering process. |
| Implementation | Code, configuration, migrations, and tests realizing an approved or explicitly accepted contract. |
| Normative | Expressing a requirement that controls conformance within its authority and status. |
| Review | Evaluation of content for correctness, consistency, risk, and readiness. Review does not itself imply approval. |
| Specification | An implementation-ready, provider-neutral behavioral contract derived from Architecture and Domain. |
| Traceability | The ability to connect intent, requirements, decisions, implementation, tests, evidence, and outcomes. |
| Verified | Checked by identified evidence. Verification scope must be stated. |
| Vision | The highest product-direction document defining purpose, principles, outcomes, and non-goals. |

## 3. Core Engineering Terms

| Term | Definition |
| --- | --- |
| Agent09 | An Engineering Operating System for AI-assisted software development. |
| Engineering Decision | A choice about intent, design, behavior, risk, implementation, verification, or operation whose rationale and consequences should remain traceable. |
| Human | The authoritative actor who provides intent, approval, review, cancellation, redirection, and final acceptance. |
| Human Authority | The principle that AI, Tools, Events, and policies do not replace final Human responsibility or invent approval. Mandatory security may still reject a Human-requested operation. |
| Local First | The principle that eligible local reasoning and local data handling are preferred by default, with external Frontier use only through governed escalation. |
| Document First | The practice of defining or updating applicable contracts before or with implementation. |
| Architecture First | The practice of establishing structure, ownership, boundaries, and contracts before selecting implementation details. |
| Provider-Neutral | Expressed without exposing a specific vendor, SDK, transport, framework, or product type. |

## 4. Work and Coordination Terms

| Term | Definition |
| --- | --- |
| Task | A durable representation of Human intent and the desired engineering outcome. |
| Task Manager | The component responsible for Task identity, lifecycle, relationships, readiness, acceptance criteria, and cancellation intent. |
| Context | Selected, classified, provenance-preserving information needed for reasoning or execution. |
| Context Item | One selected source item with identity, version, classification, relevance, and provenance. |
| Context Package | An immutable bounded set of Context Items prepared for a specific reasoning purpose. |
| Reasoning Operation | A governed request for AI-assisted analysis or generation across one or more Model Invocations. |
| Agent | A governed, provider-neutral reasoning role. It is not an autonomous authority and does not invoke Tools directly. |
| Model Invocation | One attempt to invoke one model through one provider. |
| Planner | The component that transforms Task, Context, and validated reasoning into a capability-oriented Execution Plan. |
| Execution Plan | A versioned proposal describing how a Task should be completed, including Steps, dependencies, risks, capabilities, acceptance, and approvals. |
| Plan Step | A capability-oriented unit in an Execution Plan. |
| Workflow | A durable orchestration of one approved Plan version for one Task. |
| Workflow Step | The runtime representation of a Plan Step owned by a Workflow. |
| Workflow Engine | The component owning Workflow and Step coordination, scheduling eligibility, recovery flow, and result acceptance. |
| Execution | The durable, governed performance of one Workflow Step across one or more Attempts. |
| Execution Attempt | One concrete effort within an Execution. Retry creates a new Attempt and preserves prior history. |
| Execution Engine | The component owning Execution and Attempt lifecycle, timeout, cancellation, retry, recovery, and result formation. |
| Completion Evidence | Traceable evidence used to prove acceptance conditions, such as test results, Artifacts, commits, verified remote state, or Human acceptance. |

## 5. Tool and Extension Terms

| Term | Definition |
| --- | --- |
| Capability | A provider-neutral description of executable behavior. Capability is not permission. |
| Tool | A registered, versioned, permission-declaring extension implementing one or more Capabilities. |
| Tool Host | The boundary that registers Tools, validates trust and compatibility, resolves Capabilities, and coordinates Tool Invocations. |
| Tool Invocation | One bounded request to one Tool implementation. It is distinct from Execution and Attempt. |
| Tool Registration | Governed identity, capability, permission, lifecycle, trust, health, and compatibility information for a Tool. |
| Extension | A replaceable implementation of an explicit Agent09 contract, treated as untrusted until validated and trusted. |
| Port | A provider-neutral contract required by an inner layer and implemented by an outer adapter. |
| Adapter | An outer-layer implementation translating a Port to or from a concrete technology or external system. |
| MCP | Model Context Protocol, an external integration boundary that does not bypass Agent09 authorization or execution policy. |

## 6. Data and Knowledge Terms

| Term | Definition |
| --- | --- |
| Artifact | A file or large output consumed or produced during reasoning or execution and addressed by a governed reference. |
| Authoritative Data | Data whose current meaning and mutation are governed by its owning component or source. |
| Classification | A governed handling level that controls access, storage, logging, disclosure, retention, and derived data. |
| Disclosure Package | An immutable, provider- and purpose-bound, minimally necessary Context package approved for Frontier disclosure. |
| Knowledge | Durable, governed, provenance-preserving engineering information with explicit authority, classification, version, and lifecycle. |
| Knowledge Candidate | Proposed Knowledge awaiting validation, authority determination, and required approval. |
| Memory | Bounded, expiring, non-authoritative working context for current or recent activity. |
| Provenance | Evidence identifying a data item's sources, transformations, actors, versions, and derivation. |
| Secret Reference | A scoped identifier used to retrieve a secret from an approved provider without placing the secret value in ordinary data. |
| Source of Truth | The authoritative source for a fact. A summary, index, cache, embedding, log, Memory entry, or model output does not replace it. |

## 7. Messaging and State Terms

| Term | Definition |
| --- | --- |
| Command | A request to an owning boundary to perform a state-changing operation. |
| Query | A request for information that does not mutate Domain state. |
| Result | The structured outcome of a direct operation, including success, partial success, failure, cancellation, timeout, rejection, or uncertainty. |
| Event | An immutable statement that a fact occurred. It is not a command, permission, or approval. |
| Domain Event | A fact produced by the Aggregate that owns the Domain state change. |
| Integration Event | A minimized, versioned fact communicated across component or process boundaries. |
| Audit Event | A governance- or security-relevant record with explicit actor, purpose, target, and stronger retention/integrity requirements. |
| Operational Event | A runtime or infrastructure observation that does not directly mutate Domain state. |
| Aggregate | A consistency boundary with one root that owns related invariants and state transitions. |
| Entity | A Domain object with stable identity across changes. |
| Value Object | An immutable Domain value defined by its attributes rather than independent identity. |
| State Owner | The only Aggregate or component authorized to mutate a particular state. |
| Optimistic Concurrency | Mutation control using an expected version to reject stale writes rather than silently overwrite newer state. |
| Idempotency | The property that safe repetition of the same identified operation does not create duplicate business effects. |
| Correlation | Identity linking related operations across an end-to-end Task. |
| Causation | Identity linking an operation or Event to the operation that caused it. |
| Outbox | A transactional record used to publish Events durably after state change. |
| Inbox | A durable subscriber record used to deduplicate and track Event processing. |

## 8. Failure and Authority Terms

| Term | Definition |
| --- | --- |
| Cancellation | An intentional request to stop work. It is distinct from failure, timeout, rollback, and compensation. |
| Timeout | Expiration of an allowed duration. It does not prove that an external side effect failed. |
| Failure | A classified inability to complete an operation as required. Uncertainty must not be silently classified as failure. |
| Retry | A policy-authorized new Attempt after a prior Attempt. It preserves prior history and requires idempotency and external-state safety. |
| Recovery | Evidence-based work to restore safe progress or determine authoritative state after failure or uncertainty. |
| Compensation | A separately governed action intended to address a prior side effect; it is not automatic rollback. |
| Unknown External State | A condition in which Agent09 cannot determine whether a required external side effect completed. It is neither success nor confirmed failure. |
| Escalation | A governed transition from eligible Local reasoning failures or capability limits to Frontier reasoning. |
| Frontier | An external high-capability model provider category requiring disclosure controls; it is not the default provider. |
| Human Review | Human evaluation required when policy, acceptance, uncertainty, security, or authority cannot be resolved automatically. |

## 9. Git Terms

| Term | Definition |
| --- | --- |
| Scoped Branch | A branch created for one bounded implementation, fix, refactor, test, documentation, or chore scope. |
| Protected Branch | A branch subject to repository or organization controls that restrict writes or require review/checks. |
| Direct Main Documentation Change | Documentation-only work performed on `main` after explicit Human request, when repository policy permits and verification is performed. It is not blanket permission for implementation or future pushes. |
| Remote Verification | Evidence that the intended remote branch or commit reflects a push; local state alone is insufficient. |

## 10. Usage Rules

- Use the exact term that owns the intended meaning.
- Do not use Agent, Tool, Workflow, Execution, Memory, or Knowledge interchangeably.
- Do not use approval as a synonym for review or completion.
- Do not call output successful until required validation and acceptance occur.
- Add a term here only when it is cross-cutting. Detailed state and contract vocabulary belongs in its Domain or Specification document.

## 11. References

- `docs/00-Governance/0000-DocumentHierarchy.md`
- `docs/00-Governance/0020-NamingConvention.md`
- `docs/01-vision/0001-Vision.md`
- `docs/03-Domain/0300-DomainOverview.md`
- `docs/03-Domain/0330-ExecutionModel.md`
- `docs/03-Domain/0340-ToolModel.md`
- `docs/03-Domain/0350-AgentModel.md`
- `docs/03-Domain/0360-KnowledgeModel.md`
- `docs/03-Domain/0370-EventModel.md`
