# 0460-KnowledgeSpecification.md

---

# Document Metadata

| Field                 | Value                                                                                                                                                                                                                                                                                                                                                                                            |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Document              | Knowledge Specification                                                                                                                                                                                                                                                                                                                                                                          |
| Document ID           | SPEC-0460                                                                                                                                                                                                                                                                                                                                                                                         |
| Version               | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                             |
| Status                | Draft                                                                                                                                                                                                                                                                                                                                                                                             |
| Owner                 | Agent09 Specification Team                                                                                                                                                                                                                                                                                                                                                                        |
| Primary Domain Source | `docs/03-Domain/0360-KnowledgeModel.md`                                                                                                                                                                                                                                                                                                                                                           |
| Depends On            | `AGENTS.md`, `docs/04-Specification/0400-SpecificationOverview.md`, Architecture documents `0210`-`0290`, Domain documents `0300`-`0370`, and Specifications `0410`-`0450`                                                                                                                           |
| Contextual Source     | `Agent09_Custom_GPT_Handoff.md`                                                                                                                                                                                                                                                                                                                                                             |
| Last Updated          | 2026-07-30                                                                                                                                                                                                                                                                                                                                                                                        |

---

# 1. Purpose

This document defines implementation-ready behavioral contracts for Agent09 Memory and Knowledge. It translates `0360-KnowledgeModel.md` into testable contracts for Memory, Knowledge Candidates, Knowledge Entries, immutable Knowledge Versions, governance, retrieval, persistence, indexing, failure recovery, and security without redefining Domain meaning.

The central implementation rule is:

> Memory is non-authoritative working context. Durable Knowledge is created only through explicit Candidate validation, authority determination, approval where required, promotion, and publication.

---

# 2. Scope

This Specification covers:

* Memory Scope and Memory Entry lifecycle
* Knowledge Candidate lifecycle
* Knowledge Entry and immutable Knowledge Version lifecycle
* provenance, authority, classification, validation, approval, and promotion
* publication, review, conflict, deprecation, supersession, invalidation, archival, deletion, and restoration
* governed retrieval for Humans, Context construction, planning, reasoning, execution, recovery, and review
* derived full-text, semantic, relationship, chunk, ranking, and embedding projections
* Application Services, Domain commands, queries, Events, policies, Repository Ports, and Integration Ports
* idempotency, optimistic concurrency, transaction boundaries, outbox, inbox, recovery, migration, and compatibility
* retention, privacy, secrets, Human authority, audit, and observability

---

# 3. Non-Goals

This document does not define:

* a database, object mapper, search engine, vector store, graph store, or Event transport
* a database or index schema, table, collection, field, endpoint, serialized payload, or public API
* an embedding model, ranking algorithm, chunking algorithm, parser, or confidence formula
* exact retention periods, review intervals, page sizes, timeouts, or retry counts
* a concrete approval, identity, Artifact, source, Context, backup, or secret provider
* provider SDK types, deployment topology, UI, or source-code class names

Any implementation choice in these areas MUST remain behind the Ports defined here and MUST NOT alter Domain authority.

---

# 4. Traceability

## 4.1 Primary Sources

* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/04-Specification/0400-SpecificationOverview.md`

## 4.2 Architecture Sources

* `docs/02-architecture/0200-ArchitectureOverview.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`

## 4.3 Related Sources

* `Agent09_Custom_GPT_Handoff.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/04-Specification/0420-WorkflowSpecification.md`
* `docs/04-Specification/0430-ExecutionSpecification.md`
* `docs/04-Specification/0440-ToolSpecification.md`
* `docs/04-Specification/0450-AgentSpecification.md`

---

# 5. Normative Terms

`MUST`, `MUST NOT`, `SHOULD`, `SHOULD NOT`, and `MAY` have the meanings defined by `0400-SpecificationOverview.md`.

An **authoritative read** is a read from the owning Aggregate repository or a transactionally current projection explicitly verified against it. A **derived read** is a rebuildable projection and MUST expose freshness and source-version metadata. A **Human** means an authenticated person acting within authorization; Human authorship alone does not grant unrestricted authority.

---

# 6. Ownership and Boundaries

The Memory Manager owns Memory state. The Knowledge Manager owns Candidate, Knowledge Entry, Knowledge Version, review, conflict, relationship, publication, and Knowledge lifecycle state. The Approval component owns approval state. Source systems own source content. The Artifact component owns Artifact content and lifecycle. The Context Manager owns Context Packages. Search and index adapters own only derived projections.

No component MAY mutate another owner's state directly. Cross-component outcomes MUST be observed through a Port and committed through an authorized Domain command. Events communicate facts and MUST NOT grant authority, approval, classification clearance, or mutation permission.

The Domain Layer MUST remain independent of persistence, search, embedding, provider, Tool, filesystem, and network implementations. Application Services coordinate use cases through provider-neutral Ports. Infrastructure and Integration adapters MUST NOT implement Knowledge governance policy.

---

# 7. Aggregate Contracts

## 7.1 Memory Aggregate

Requirement ID: `SPEC-0460-AGG-001`.

The implementation MAY choose `MemoryScope` or `MemoryEntry` as the persistence Aggregate root, as allowed by the Domain model, but it MUST enforce the same invariants and concurrency boundary. Memory state MUST preserve stable scope and Entry identities, explicit scope, project and subject boundaries, content or Artifact reference, source, provenance, classification, purpose where required, derived status, creation and expiry, retention, lifecycle, supersession, redaction or deletion evidence, and version.

Memory content is non-authoritative even when it quotes an authoritative source or Human decision. Normal retrieval MUST label it `NonAuthoritative`, preserve source references, and exclude expired, deleted, redacted-content, archived, and superseded Entries unless an authorized historical query explicitly requests them.

## 7.2 Knowledge Candidate Aggregate

Requirement ID: `SPEC-0460-AGG-002`.

The Candidate Aggregate MUST own Candidate identity and version, type, proposed immutable content or Artifact reference, proposed scope and classification, provenance, source references, derivation metadata, authority proposal, validation records, conflict observations, approval requirements and observations, lifecycle, promotion reference, rejection or expiration reason, and immutable transition history.

It MUST NOT own Approval state, source or Artifact content, Knowledge Entry state, search state, Task state, or Workflow state. An approved Candidate is permission to attempt promotion under the bound facts; it is not itself published Knowledge.

## 7.3 Knowledge Entry Aggregate

Requirement ID: `SPEC-0460-AGG-003`.

The Knowledge Entry Aggregate MUST own stable Entry identity, Knowledge Type, scope, lifecycle, Aggregate version, zero or more immutable Knowledge Versions, at most one active Version reference, provenance and authority records, classification, relationships, conflicts, reviews, publication, supersession, retention, deletion tombstone where required, and immutable transition history.

The Entry MUST NOT own source content, Artifact content or lifecycle, Approval state, Context state, search index, embedding vectors, external-system state, Task state, or Workflow state.

## 7.4 Knowledge Version

Requirement ID: `SPEC-0460-AGG-004`.

Each Knowledge Version MUST have a stable Version ID, owning Entry ID, monotonic version number, immutable content or Artifact reference, title and structured fields, content hash, provenance, authority, classification, source references and source versions, creator, creation time, approval reference where applicable, effective period, review deadline, and schema version.

After creation, a Version MUST NOT be edited. Any material change to meaning, instruction, procedure, scope, classification, authority, source basis, safety, compatibility, environment applicability, or recommended action MUST create a new Version. A non-material display correction MAY be separate auditable metadata only when it cannot alter retrieval meaning, authority, classification, source interpretation, or content hash.

---

# 8. Global Invariants

Requirement ID: `SPEC-0460-INV-001`.

The implementation MUST enforce all of the following:

1. Memory is always non-authoritative and MUST NOT become Knowledge automatically.
2. Task completion, Workflow completion, Execution success, Tool output, model output, feedback, usage, Event delivery, indexing, ranking, or embedding MUST NOT promote or publish Knowledge automatically.
3. Candidate content, provenance, scope, classification, derivation, validation, approval binding, and transition history remain traceable.
4. A secret-bearing Memory Entry or Candidate MUST be rejected or redacted before durable ordinary storage; plaintext secrets MUST never be Knowledge.
5. Unvalidated Candidates cannot promote. Candidates requiring approval cannot promote without a valid version- and scope-bound approval observation.
6. Knowledge provenance, authority, scope, and classification are explicit and version-specific.
7. AI confidence, ranking score, similarity, frequency of use, or Tool success is not authority.
8. A published Version is immutable, and an Entry has at most one active Version.
9. Publication MUST NOT broaden scope, authority, classification clearance, or approval.
10. Source documents remain authoritative for their declared scope; a derived Knowledge projection MUST yield to a conflicting authoritative source.
11. Unresolved critical conflict is visible and blocks automated use and publication.
12. Superseded, invalidated, archived, deleted, expired, or unavailable content is never silently returned as current.
13. Derived search, chunks, embeddings, caches, ranking features, quality scores, and read models are non-authoritative and rebuildable.
14. A missing or stale index MUST NOT invalidate, create, promote, publish, supersede, or delete authoritative Knowledge.
15. Stale mutations are rejected. No retry may reuse a decision made against an obsolete Aggregate, Candidate, source, approval, authority, or classification version.
16. Human authority is final. AI and Tools MAY propose, validate mechanically, summarize, rank, and identify conflicts, but MUST NOT approve their own output, grant authority, lower classification, hide conflict, or perform privileged invalidation or deletion.

---

# 9. State Models

## 9.1 Memory States and Transitions

Requirement ID: `SPEC-0460-STATE-001`.

Memory states are `Active`, `Superseded`, `Expired`, `Deleted`, `Redacted`, and `Archived`. The only ordinary transitions are:

| From     | To                                                               |
| -------- | ---------------------------------------------------------------- |
| New      | `Active`                                                         |
| `Active` | `Superseded`, `Expired`, `Deleted`, `Redacted`, or `Archived`     |

These lifecycle outcomes do not return to `Active`. Corrected, restored, or renewed content MUST be represented by a new Entry linked to the prior Entry. Expiry may be detected by time, but a durable transition MUST be committed before historical state reports `Expired`; eligibility checks MUST exclude an Entry immediately once its expiry is observed even if the expiry worker is delayed.

## 9.2 Candidate States and Transitions

Requirement ID: `SPEC-0460-STATE-002`.

Candidate states are `Created`, `Validating`, `AwaitingConflictResolution`, `AwaitingAuthority`, `AwaitingApproval`, `Approved`, `Rejected`, `Expired`, `Promoted`, `Cancelled`, and `Archived`.

| From                               | Allowed targets                                                                                              |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| New                                | `Created`                                                                                                    |
| `Created`                          | `Validating`, `Expired`, `Cancelled`, `Archived`                                                             |
| `Validating`                       | `AwaitingConflictResolution`, `AwaitingAuthority`, `AwaitingApproval`, `Approved`, `Rejected`, `Expired`, `Cancelled` |
| `AwaitingConflictResolution`       | `Validating`, `AwaitingAuthority`, `AwaitingApproval`, `Approved`, `Rejected`, `Expired`, `Cancelled`       |
| `AwaitingAuthority`                | `Validating`, `AwaitingApproval`, `Approved`, `Rejected`, `Expired`, `Cancelled`                            |
| `AwaitingApproval`                 | `Approved`, `Rejected`, `Expired`, `Cancelled`, `Validating`                                                |
| `Approved`                         | `Promoted`, `Expired`, `Cancelled`, `Validating`                                                            |
| `Rejected`, `Expired`, `Cancelled` | `Archived`                                                                                                   |
| `Promoted`                         | `Archived`                                                                                                   |

Returning to `Validating` requires a changed material observation, source, authority, conflict resolution, approval invalidation, or policy version and MUST preserve all prior validation. Terminal or archived Candidate content MUST NOT be rewritten.

## 9.3 Knowledge Entry States and Transitions

Requirement ID: `SPEC-0460-STATE-003`.

Knowledge Entry states are `Draft`, `Active`, `UnderReview`, `Conflicted`, `Deprecated`, `Superseded`, `Invalidated`, `Archived`, and `Deleted`.

| From          | Allowed targets                                                                                         |
| ------------- | ------------------------------------------------------------------------------------------------------- |
| New           | `Draft`                                                                                                 |
| `Draft`       | `Active`, `UnderReview`, `Archived`, `Deleted`                                                          |
| `Active`      | `UnderReview`, `Conflicted`, `Deprecated`, `Superseded`, `Invalidated`, `Archived`, `Deleted`          |
| `UnderReview` | `Active`, `Conflicted`, `Deprecated`, `Superseded`, `Invalidated`, `Archived`, `Deleted`               |
| `Conflicted`  | `UnderReview`, `Active`, `Deprecated`, `Superseded`, `Invalidated`, `Archived`, `Deleted`              |
| `Deprecated`  | `UnderReview`, `Superseded`, `Invalidated`, `Archived`, `Deleted`                                      |
| `Superseded`  | `Archived`, `Deleted`                                                                                    |
| `Invalidated` | `UnderReview`, `Archived`, `Deleted`                                                                    |
| `Archived`    | `UnderReview`, `Deleted`                                                                                 |

Restoration from `Archived` MUST enter `UnderReview`; it MUST NOT automatically republish the prior Version. Restoration of invalidated content means review, not reversal of historical invalidation. `Deleted` has no ordinary restoration transition. If policy permits recovery from a soft-deletion tombstone, the implementation MUST restore into `UnderReview` through an explicit privileged recovery process, retain the tombstone and audit history, and require revalidation and republication. Hard-deleted content cannot be restored by this Domain command.

Every accepted transition MUST increment the owning Aggregate version and atomically persist transition evidence and Domain Events. Unlisted transitions MUST return the applicable invalid-transition error.

---

# 10. Application Services

## 10.1 Memory Application Service

Requirement ID: `SPEC-0460-APP-001`.

The Memory Application Service MUST authorize scope and purpose, validate structure and source, classify and scan content, apply bounded retention, load and invoke the owning Aggregate, persist with optimistic concurrency and outbox records, coordinate Artifact references, and return provider-neutral results. It MAY schedule expiry and consolidation. It MUST NOT represent Memory as authority or issue promotion without creating a separate Candidate command.

## 10.2 Knowledge Governance Application Service

Requirement ID: `SPEC-0460-APP-002`.

The Knowledge Governance Application Service MUST coordinate Candidate capture, source and Artifact verification, validation, authority proposal, conflict detection, approval request and observation, promotion, publication, review, classification and authority changes, supersession, invalidation, archival, deletion, restoration, and audit.

For each mutation it MUST identify the caller, authorize the operation, validate input, load authoritative state and policy inputs, invoke Domain behavior, save state and outbox atomically, and invoke external Ports only outside that transaction unless a documented local unit of work includes the relevant repositories. It MUST never infer approval from an Event or mutate Aggregate fields directly.

## 10.3 Knowledge Retrieval Application Service

Requirement ID: `SPEC-0460-APP-003`.

The Retrieval Service MUST apply authorization, project and scope isolation, classification clearance, purpose-specific authority threshold, lifecycle eligibility, effective period, review state, retention, conflict policy, and result limits before disclosure. It MAY use search to discover candidate IDs, but MUST resolve selected IDs to authoritative Versions or a verified current projection before returning governed results.

The service MUST return authority, provenance, active Version ID, scope, classification, derived status, conflict and lifecycle warnings, freshness, omitted-result reasons where safe, and source references. It MUST NOT return only index text as authoritative content.

## 10.4 Indexing and Recovery Coordinators

Requirement ID: `SPEC-0460-APP-004`.

The Indexing Coordinator consumes committed Events through an inbox, obtains authorized source Versions, builds derived projections, and records index generation and source Version. The Recovery Coordinator discovers incomplete governance operations, unpublished outbox records, failed inbox deliveries, stale projections, due reviews, expired Memory and Candidates, and incomplete deletion propagation. Both coordinators MUST use explicit commands for Domain mutation and MUST be safe under restart and duplicate execution.

---

# 11. Common Command Contract

Requirement ID: `SPEC-0460-CMD-000`.

Every retryable modifying command MUST carry a command or idempotency identity, actor or trusted component, correlation, purpose, project and scope, classification context, and target expected version except initial creation. Commands using source, Artifact, approval, Context, Candidate, or Knowledge state MUST bind the observed identity and version or hash where available.

Authorization, secret scanning, structural validation, idempotency lookup, expected-version validation, and applicable source and approval freshness checks MUST occur before protected mutation. Rejection MUST produce no success transition or success Event.

---

# 12. Memory Command Family

| Requirement ID       | Command                              | Required behavior |
| -------------------- | ------------------------------------ | ----------------- |
| `SPEC-0460-MEM-001`  | `CreateMemoryScope`                  | Create a stable, explicit, authorized scope with project or subject boundary, classification, parent constraints, retention policy, and expiry where required; emit `MemoryScopeCreated`. |
| `SPEC-0460-MEM-002`  | `CreateMemoryEntry`                  | Validate scope, source, provenance, purpose, content or Artifact, classification, derived flag, secret exclusion, and bounded retention; create `Active`; emit `MemoryEntryCreated`. |
| `SPEC-0460-MEM-003`  | `SupersedeMemoryEntry`               | Require active prior Entry, valid replacement in the same or authorized narrower scope, and expected version; preserve both and emit `MemoryEntrySuperseded`. |
| `SPEC-0460-MEM-004`  | `ExpireMemoryEntry`                  | Require observed expiry or authorized early-expiry policy; exclude normal retrieval, preserve history, and emit `MemoryEntryExpired`. |
| `SPEC-0460-MEM-005`  | `RedactMemoryEntry`                  | Require authority, reason, affected content, policy, and replacement or removal evidence; prevent sensitive content retrieval and emit `MemoryEntryRedacted`. |
| `SPEC-0460-MEM-006`  | `DeleteMemoryEntry`                  | Require authorization, retention and hold decision, reason, and expected version; remove normal content, retain permitted tombstone and audit, initiate derived cleanup, and emit `MemoryEntryDeleted`. |
| `SPEC-0460-MEM-007`  | `ArchiveMemoryEntry`                 | Require policy eligibility; preserve content and provenance outside normal retrieval and emit `MemoryEntryArchived`. |
| `SPEC-0460-MEM-008`  | `ConsolidateMemory`                  | Bind all source Entry versions, record transformation, omissions, author or model provenance, and hash; create a new non-authoritative Entry and emit `MemoryConsolidated`; sources remain unchanged unless separately superseded. |
| `SPEC-0460-MEM-009`  | `CreateKnowledgeCandidateFromMemory` | Create a distinct Candidate through Candidate creation with Memory source versions and transformation provenance; MUST NOT change Memory authority or auto-promote. |

`0360-KnowledgeModel.md` lists `AddMemoryEntry` in its family but defines `CreateMemoryEntry` in its detailed contract. This Specification uses `CreateMemoryEntry` as the canonical semantic command and treats `AddMemoryEntry` only as the family label, not a second Domain operation. A public alias requires an API compatibility decision and MUST have identical idempotency semantics.

---

# 13. Candidate Command Family

| Requirement ID       | Command                                    | Required behavior |
| -------------------- | ------------------------------------------ | ----------------- |
| `SPEC-0460-CAN-001`  | `CreateKnowledgeCandidate`                 | Create `Created` with immutable proposed content, type, scope, sources, provenance, classification, authority proposal, derivation metadata, correlation, and idempotency; emit `KnowledgeCandidateCreated`. |
| `SPEC-0460-CAN-002`  | `ValidateKnowledgeCandidate`               | Enter or record `Validating`; evaluate structure, source existence/version, provenance, integrity, classification, secrets, scope, duplication, conflict, authority, temporal validity, and policy; preserve evidence and emit validation Events. |
| `SPEC-0460-CAN-003`  | `RecordCandidateProvenance`                | Add immutable source and transformation evidence, requiring source identity and version where available; changed material provenance invalidates prior approval and returns to validation. |
| `SPEC-0460-CAN-004`  | `RecordCandidateAuthorityProposal`         | Record level, source, scope, rationale, effective period, policy version, and proposer; AI or Tool proposals remain non-authoritative; material change invalidates prior approval. |
| `SPEC-0460-CAN-005`  | `RecordCandidateConflict`                  | Preserve all contradictory sources, scope, time, authority, severity, and evidence; move to `AwaitingConflictResolution` when blocking; emit `KnowledgeCandidateConflictDetected`. |
| `SPEC-0460-CAN-006`  | `RequestKnowledgeApproval`                 | Require passed prerequisite validation and explicit target operation, Candidate version, content hash, scope, classification, authority, expiry, and approver role; move to `AwaitingApproval`; emit `KnowledgeCandidateApprovalRequested`; Application coordination requests Approval separately. |
| `SPEC-0460-CAN-007`  | `RecordKnowledgeApprovalObservation`       | Validate Approval identity, decision, approver, Candidate and content binding, operation, scope, authority, classification, expiration, revocation, policy, and uses through the Approval Port; store an observation only. |
| `SPEC-0460-CAN-008`  | `ApproveKnowledgeCandidate`                | Require all validations current and a valid approval when policy requires; bind approval to exact Candidate version and facts, move to `Approved`, and emit `KnowledgeCandidateApproved`. Policy auto-approval is allowed only for an explicitly governed type and MUST NOT be AI self-approval. |
| `SPEC-0460-CAN-009`  | `RejectKnowledgeCandidate`                 | Require reason, actor or policy, evidence, and expected version; preserve the proposal and emit `KnowledgeCandidateRejected`. |
| `SPEC-0460-CAN-010`  | `ExpireKnowledgeCandidate`                 | Require stale source, expired approval, elapsed deadline, changed project basis, or policy reason; preserve history and emit `KnowledgeCandidateExpired`. |
| `SPEC-0460-CAN-011`  | `CancelKnowledgeCandidate`                 | Require authorized actor or owning process and reason; stop governance without implying rejection; emit `KnowledgeCandidateCancelled`. |
| `SPEC-0460-CAN-012`  | `PromoteKnowledgeCandidate`                | Require `Approved`, current provenance, authority, classification, source, secret check, conflict decision, target decision, Candidate version, and authorization; atomically create or update the Entry and Version and mark `Promoted`; emit promotion and creation Events. |
| `SPEC-0460-CAN-013`  | `ArchiveKnowledgeCandidate`                | Require eligible terminal Candidate and retention policy; exclude active governance, preserve history, and emit `KnowledgeCandidateArchived`. |

Validation outcomes MUST be one of `Valid`, `Invalid`, `Incomplete`, `MissingProvenance`, `MissingAuthority`, `ConflictDetected`, `DuplicateDetected`, `SensitiveContentDetected`, `SecretDetected`, `Stale`, `RequiresHumanReview`, or `RequiresApproval`, with reason codes and policy version. Validation success alone MUST NOT publish Knowledge.

---

# 14. Knowledge Entry Command Family

| Requirement ID       | Command                           | Required behavior |
| -------------------- | --------------------------------- | ----------------- |
| `SPEC-0460-KNW-001`  | `CreateKnowledgeEntry`            | Create stable identity in `Draft`, explicit type and scope, no active Version, and emit `KnowledgeEntryCreated`; ordinary creation MUST be tied to an approved promotion or authorized administrative import. |
| `SPEC-0460-KNW-002`  | `AddKnowledgeVersion`             | Require approved Candidate or equivalent governed import, immutable content, provenance, authority, classification, sources, approval, expected Entry version, and next unique monotonic number; keep active Version unchanged; emit `KnowledgeVersionCreated`. |
| `SPEC-0460-KNW-003`  | `PublishKnowledgeVersion`         | Require existing unpublished valid Version, authority, approval, scope, classification, source validity, review schedule, no blocking conflict, and expected Entry version; select it as sole active Version, move to `Active`, preserve prior Versions, create publication record, and emit `KnowledgeVersionPublished`. |
| `SPEC-0460-KNW-004`  | `StartKnowledgeReview`            | Require trigger, target active Version, reviewer requirement, source and policy snapshots; move to `UnderReview`, create Review record, and emit `KnowledgeReviewStarted`. |
| `SPEC-0460-KNW-005`  | `ConfirmKnowledge`                | Require completed current review with valid source, authority, classification, scope, conflict, and approval checks; close review, return to `Active`, schedule next review, and emit `KnowledgeReviewCompleted`. |
| `SPEC-0460-KNW-006`  | `RecordKnowledgeConflict`         | Require material contradiction and evidence; create immutable Conflict record and relationship, move to `Conflicted` when blocking, and emit `KnowledgeConflictDetected`. |
| `SPEC-0460-KNW-007`  | `ResolveKnowledgeConflict`        | Require conflict ID, authority, scope and temporal decisions, evidence, resolution type, Human or authorized policy actor, and expected version; preserve both sides, close conflict, select an allowed resulting state, and emit `KnowledgeConflictResolved`. |
| `SPEC-0460-KNW-008`  | `DeprecateKnowledge`              | Require reason, authority, expected version, and optional replacement; move to `Deprecated`, preserve readability with warning, and emit `KnowledgeDeprecated`. |
| `SPEC-0460-KNW-009`  | `SupersedeKnowledge`              | Require valid replacement Entry or Version, scope compatibility, authority, approval where required, migration guidance, and expected version; preserve old content, direct default retrieval to replacement, and emit `KnowledgeSuperseded`. |
| `SPEC-0460-KNW-010`  | `InvalidateKnowledge`             | Require evidence of wrong, unsafe, revoked, corrupted, incompatible, or inapplicable content, authorized governed decision, impact analysis, and expected version; stop normal retrieval, trigger dependent review and index removal, and emit `KnowledgeInvalidated`. AI and Tools cannot make this decision alone. |
| `SPEC-0460-KNW-011`  | `ArchiveKnowledge`                | Require eligibility, retention and hold decision, and authorization; preserve all Versions and governance history outside normal retrieval and emit `KnowledgeArchived`. |
| `SPEC-0460-KNW-012`  | `DeleteKnowledge`                 | Require privileged authorization, purpose, legal/privacy/security basis, hold check, dependency impact, deletion mode, and expected version; stop retrieval, preserve only permitted tombstone and audit, coordinate Artifact/source and derived cleanup, and emit `KnowledgeDeleted`. |
| `SPEC-0460-KNW-013`  | `RestoreArchivedKnowledge`        | Require archived or policy-permitted soft-deleted state, recoverable content, integrity verification, authorization, retention and hold decision, and expected version; enter `UnderReview`, retain history, avoid automatic publication, and emit `KnowledgeRestored`. |
| `SPEC-0460-KNW-014`  | `AddKnowledgeRelationship`        | Require valid endpoints, type, rationale, scope, classification, authorization, cycle and direction validation, and expected version; relationships do not transfer authority; emit `KnowledgeRelationshipAdded`. |
| `SPEC-0460-KNW-015`  | `RemoveKnowledgeRelationship`     | Require relationship identity, reason, authorization, dependency and policy checks, and expected version; preserve history and emit `KnowledgeRelationshipRemoved`. |
| `SPEC-0460-KNW-016`  | `ChangeKnowledgeClassification`   | Require source analysis, target classification, affected Versions and derivatives, authority, and expected version; lowering requires explicit approval and audit; material change creates a new Version before publication; emit `KnowledgeClassificationChanged`. |
| `SPEC-0460-KNW-017`  | `ChangeKnowledgeAuthority`        | Require authority source, level, scope, effective period, rationale, approval, conflict analysis, and expected version; authority change is version-specific and material; emit `KnowledgeAuthorityChanged`. |
| `SPEC-0460-KNW-018`  | `ScheduleKnowledgeReview`         | Require Entry and Version, trigger or due time, policy version, reviewer role, and expected version; scheduling MUST NOT itself start or complete review. |
| `SPEC-0460-KNW-019`  | `RecordKnowledgeUsage`            | Record minimized purpose, requester category, selected Version, Context or operation reference, time, and authorization decision; usage MUST NOT increase authority; emit `KnowledgeUsageRecorded`. |
| `SPEC-0460-KNW-020`  | `RecordKnowledgeFeedback`         | Record bounded feedback, target Version, source, classification, evidence, and time; feedback MAY trigger review through a separate command and MUST NOT directly mutate content or authority; emit `KnowledgeFeedbackRecorded`. |

Redaction of published content is a material change and MUST use Candidate or governed-version creation, publication, and cleanup. Emergency disclosure prevention MAY immediately make the affected Entry unavailable before the redacted replacement is published, with mandatory audit.

---

# 15. Promotion and Publication Transactions

Requirement ID: `SPEC-0460-TXN-001`.

Promotion to a new Entry or Version MUST produce one business effect. Where Candidate and Knowledge repositories share a local transaction boundary, Candidate `Promoted`, Entry mutation, Version creation, provenance, authority, transition records, unique promotion record, and outbox records MUST commit atomically. Where one local transaction cannot span the Aggregates, a durable promotion process MUST reserve a unique Candidate promotion identity, perform idempotent steps, expose incomplete state, and reconcile to exactly one Version or no promotion; it MUST never report success while Candidate and Knowledge results disagree.

Publication is a separate Entry command unless the approved promotion request explicitly includes publication and the same governance preconditions are revalidated in one documented transaction. Indexing is always outside the authoritative promotion or publication transaction. Failure to index MUST NOT roll back valid Knowledge.

---

# 16. Query Contracts

## 16.1 Common Query Rules

Requirement ID: `SPEC-0460-QRY-000`.

Every query MUST identify requester, purpose, project and scope, classification clearance, requested consistency, and bounded result size. Historical, archived, invalidated, superseded, expired, deleted-tombstone, conflict, usage, and audit queries require explicit filters and stronger authorization where applicable. Pagination MUST use stable ordering and opaque continuation state without secrets. Authorization and classification MUST be reevaluated on every page.

## 16.2 Memory Query Family

Requirement ID: `SPEC-0460-QRY-001`.

The family comprises `GetMemoryEntry`, `GetMemoryScope`, `SearchActiveMemory`, `GetTaskMemory`, `GetWorkflowMemory`, `GetReasoningMemory`, `GetRecentMemory`, `GetExpiredMemory`, `GetSupersededMemory`, and `GetMemoryProvenance`.

ID and scope reads SHOULD be transactionally current. Search MAY be eventually consistent but MUST recheck lifecycle, expiry, project, subject, classification, and supersession before return. Every returned Entry MUST be labeled non-authoritative and include source, provenance, derived status, version, lifecycle, expiry, and freshness. Historical queries MUST never reintroduce content into ordinary Context eligibility.

## 16.3 Candidate Query Family

Requirement ID: `SPEC-0460-QRY-002`.

The family comprises `GetKnowledgeCandidate`, `GetCandidateValidation`, `GetCandidateProvenance`, `GetCandidateAuthorityProposal`, `GetCandidateConflict`, `GetCandidatesAwaitingApproval`, `GetApprovedCandidates`, `GetRejectedCandidates`, `GetPromotedCandidates`, `GetCandidatesByTask`, and `GetCandidatesByWorkflow`.

Governance decisions MUST use authoritative Candidate state. Queue-style lists MAY be projections but MUST expose Candidate version and freshness and MUST be reloaded before mutation. Approval queues MUST exclude or warn on expired, revoked, changed, or already-used approval bindings.

## 16.4 Knowledge Query Family

Requirement ID: `SPEC-0460-QRY-003`.

The family comprises `GetKnowledgeEntry`, `GetKnowledgeVersion`, `GetActiveKnowledgeVersion`, `GetKnowledgeHistory`, `GetKnowledgeProvenance`, `GetKnowledgeAuthority`, `GetKnowledgeClassification`, `GetKnowledgeRelationships`, `GetKnowledgeConflicts`, `GetKnowledgeBySource`, `GetKnowledgeByTask`, `GetKnowledgeByWorkflow`, `GetKnowledgeUnderReview`, `GetConflictedKnowledge`, `GetDeprecatedKnowledge`, `GetSupersededKnowledge`, `GetInvalidatedKnowledge`, `GetKnowledgeReviewSchedule`, and `GetKnowledgeUsageHistory`.

Current Entry, active Version, authority, classification, conflict, and publication decisions MUST use authoritative or transactionally current state. History returns immutable Version and transition identities. Restricted provenance and usage details MUST be minimized to the requester's need. A tombstone query MUST return no deleted content.

## 16.5 Search Query Family

Requirement ID: `SPEC-0460-QRY-004`.

The family comprises `SearchKnowledge`, `SearchKnowledgeByType`, and `SearchKnowledgeByScope`; structured variants MAY also filter source, Task, Workflow, authority, lifecycle, review, relationship, and effective time.

Search MUST:

* filter authorization, project, scope, and classification before ranking and again before disclosure
* exclude invalidated, deleted, archived, and expired content from normal search
* exclude superseded and deprecated content by default or label it under an explicit historical request
* exclude critical unresolved conflicts from automated-use results and expose warnings where conflict retrieval is allowed
* resolve result identity to the active authoritative Version before use
* expose index generation, source Version, freshness, lag, ranking basis category, and partial-result status
* return deterministic stable ordering for equal ranking observations
* treat lexical score, semantic similarity, embedding distance, popularity, feedback, and quality score as non-authoritative observations

If search is unavailable or stale beyond policy, the service MUST return `KnowledgeSearchUnavailable`, `KnowledgeIndexStale`, or a clearly marked authorized structured-retrieval fallback. It MUST NOT silently return stale index content as current Knowledge.

## 16.6 Context Retrieval Contract

Requirement ID: `SPEC-0460-QRY-005`.

Retrieval for Context construction MUST return immutable Context Items or source references containing Entry ID, exact Version ID, content hash, authority, provenance, classification, scope, lifecycle and conflict warnings, effective time, derived status, and selection observation. Memory and Knowledge MUST remain distinguishable. Memory MUST NOT override Knowledge or authoritative source documents. The Context Manager owns token budgeting, final selection, omissions, and Context Package identity.

---

# 17. Domain Event Contracts

## 17.1 Event Envelope

Requirement ID: `SPEC-0460-EVT-001`.

Every Event MUST contain Event ID, type, schema version, source Aggregate type and ID, source Aggregate version, applicable Memory, Candidate, Entry and Version IDs, project and related Task or Workflow IDs where applicable, occurred time, actor or component, correlation, causation, classification, and minimized payload. Events are immutable, contain no secret values, and are ordered only within the documented source Aggregate stream unless stronger ordering is explicitly provided.

## 17.2 Memory Event Family

Requirement ID: `SPEC-0460-EVT-002`.

The family is `MemoryScopeCreated`, `MemoryEntryCreated`, `MemoryEntrySuperseded`, `MemoryEntryExpired`, `MemoryEntryRedacted`, `MemoryEntryDeleted`, `MemoryEntryArchived`, and `MemoryConsolidated`.

Payloads MUST identify scope or Entry, resulting state and version, source or replacement references, policy and reason where applicable, and retention-safe metadata. Redaction and deletion Events MUST NOT contain removed content.

## 17.3 Candidate Event Family

Requirement ID: `SPEC-0460-EVT-003`.

The family is `KnowledgeCandidateCreated`, `KnowledgeCandidateValidationStarted`, `KnowledgeCandidateValidated`, `KnowledgeCandidateValidationFailed`, `KnowledgeCandidateConflictDetected`, `KnowledgeCandidateAwaitingAuthority`, `KnowledgeCandidateApprovalRequested`, `KnowledgeCandidateApproved`, `KnowledgeCandidateRejected`, `KnowledgeCandidateExpired`, `KnowledgeCandidateCancelled`, `KnowledgeCandidatePromoted`, and `KnowledgeCandidateArchived`.

Payloads MUST identify Candidate version and content hash, resulting lifecycle, policy version, evidence references, approval or promotion references where applicable, and reason codes. Approval request and approval observation Events MUST NOT themselves authorize promotion.

## 17.4 Knowledge Event Family

Requirement ID: `SPEC-0460-EVT-004`.

The family is `KnowledgeEntryCreated`, `KnowledgeVersionCreated`, `KnowledgeVersionPublished`, `KnowledgeReviewStarted`, `KnowledgeReviewCompleted`, `KnowledgeConflictDetected`, `KnowledgeConflictResolved`, `KnowledgeAuthorityChanged`, `KnowledgeClassificationChanged`, `KnowledgeRelationshipAdded`, `KnowledgeRelationshipRemoved`, `KnowledgeDeprecated`, `KnowledgeSuperseded`, `KnowledgeInvalidated`, `KnowledgeArchived`, `KnowledgeDeleted`, `KnowledgeRestored`, `KnowledgeUsageRecorded`, and `KnowledgeFeedbackRecorded`.

Payloads MUST identify Entry and exact Version where relevant, resulting Entry state and version, active Version reference when changed, policy and approval references, replacement or conflict references, and classification-safe reason and evidence references. Publication MUST identify publication record and prior active Version. Deletion Events MUST contain tombstone-safe metadata only.

## 17.5 Publication, Delivery, and Replay

Requirement ID: `SPEC-0460-EVT-005`.

Events requiring publication MUST be written to an outbox atomically with source state. Delivery is at least once; consumers MUST deduplicate by Event ID and preserve handler contract version. Replayed or out-of-order index Events MUST compare source Aggregate and Version generation and MUST NOT resurrect superseded, invalidated, archived, or deleted content. Integration Events SHOULD minimize content and MAY reference authorized Artifacts rather than embed full Knowledge.

---

# 18. Policy Contracts

| Requirement ID       | Policy                        | Required inputs and decisions |
| -------------------- | ----------------------------- | ----------------------------- |
| `SPEC-0460-POL-001`  | Memory Retention Policy       | Scope, purpose, content type, classification, source, sensitivity, project policy, creation and last-use observations; decide expiry, extension eligibility, archival, deletion, or deny. Retention is bounded. |
| `SPEC-0460-POL-002`  | Knowledge Validation Policy   | Structure, provenance, source identity/version/availability, integrity, authority, classification, scope, conflict, duplication, temporal validity, secrets, and policy compliance; return the Candidate validation outcomes with reasons. |
| `SPEC-0460-POL-003`  | Knowledge Promotion Policy    | Candidate state/version, type, content hash, provenance, authority, classification, conflict, duplication, approval, target, source freshness, and scope; decide `CreateNewEntry`, `CreateNewVersion`, `Merge`, `LinkOnly`, `AwaitApproval`, `ResolveConflict`, `Reject`, or `Expire`. |
| `SPEC-0460-POL-004`  | Knowledge Authority Policy    | Source type and authority, approver, scope, derivation, effective time, conflict, Human ownership, and policy precedence; return explicit authority level and rationale. Missing facts default to `Unknown` or deny. |
| `SPEC-0460-POL-005`  | Knowledge Retrieval Policy    | Requester, purpose, project, scope, clearance, lifecycle, authority threshold, freshness, effective period, review, conflict, source availability, and limits; decide include, include-with-warning, verify-source, or exclude. |
| `SPEC-0460-POL-006`  | Knowledge Conflict Policy     | Sources, authority, scope, time, project and security precedence, severity, evidence, and required Human decision; decide contextual coexistence, new Version, deprecate, supersede, invalidate, remain unresolved, or Human review. |
| `SPEC-0460-POL-007`  | Knowledge Review Policy       | Type, active Version, source changes, review deadline, authority, conflict, classification, feedback, policy changes, environment, and reviewer role; decide confirm, new Version, conflict, deprecate, invalidate, supersede, approval required, source unavailable, or Human review. |
| `SPEC-0460-POL-008`  | Classification Policy         | All material sources, transformations, scope, target use, redaction evidence, and actor authority; return storage, Event, Artifact, index, Context, and disclosure classifications. Derived output defaults to the most restrictive material source. |
| `SPEC-0460-POL-009`  | Deletion and Restoration Policy | Privacy/legal/security basis, holds, retention, dependencies, provenance obligations, source and Artifact ownership, deletion mode, recoverability, and actor; decide deny, redact, archive, soft delete, hard delete, or restore-to-review. |

Policies MUST be deterministic for identical inputs, versioned, provider-neutral, side-effect free, return reason codes, preserve security precedence, and default deny when required authority or classification facts are unavailable.

---

# 19. Port Contracts

## 19.1 Repository Ports

| Requirement ID       | Port                           | Required operations |
| -------------------- | ------------------------------ | ------------------- |
| `SPEC-0460-REP-001`  | Memory Repository              | Create/load Scope; create/load/save Entry with expected version; enumerate due expiry and authorized scoped Entries; load historical/tombstone records; atomically coordinate outbox. |
| `SPEC-0460-REP-002`  | Knowledge Candidate Repository | Create/load/save with expected version; reserve and read unique promotion result; query recoverable and governance states; preserve validation and transitions; coordinate outbox. |
| `SPEC-0460-REP-003`  | Knowledge Repository           | Create/load/save Entry with expected version; load exact immutable Version and active Version; load history; enforce unique Version identity/number and one active Version; enumerate review and recovery work; coordinate outbox. |
| `SPEC-0460-REP-004`  | Governance Record Repository   | Persist or load provenance, conflict, review, relationship, publication, usage, feedback, retention, and tombstone records where not embedded in the owning Aggregate, without creating a second authority. |

Load outcomes MUST distinguish `Found`, `NotFound`, `Archived`, `DeletedTombstone`, `VersionUnavailable`, `AccessDenied`, `UnsupportedVersion`, `CorruptedState`, and `StorageUnavailable`. A partial or corrupted Aggregate MUST NOT be returned as valid. Save outcomes MUST distinguish `Saved`, `VersionConflict`, `DuplicateIdentity`, `ConstraintViolation`, `StorageUnavailable`, and `TransactionFailed`.

## 19.2 Knowledge Search Port

Requirement ID: `SPEC-0460-PORT-001`.

The Search Port MAY discover candidate Entry and Version IDs using structured, lexical, semantic, temporal, and relationship criteria. Requests MUST carry project, allowed scopes, classification ceiling, lifecycle eligibility, purpose, bounded limit, and continuation. Results MUST carry identity, indexed source Version, generation, ranking observations, index freshness, partial status, and adapter-safe diagnostics. It MUST NOT assert truth, approval, authority, or current lifecycle.

## 19.3 Knowledge Index Port

Requirement ID: `SPEC-0460-PORT-002`.

The Index Port MUST support idempotent upsert of an authorized Version projection, removal by Entry and Version, tombstone application, generation inspection, stale detection, bounded rebuild, rebuild checkpoint, and health status. An index request MUST bind source Version, content hash, classification, scope, lifecycle, derivation and embedding model metadata where applicable, and idempotency identity. It MUST reject an older generation after a newer removal or update.

## 19.4 Source Port

Requirement ID: `SPEC-0460-PORT-003`.

The Source Port MUST resolve and verify provider-neutral source references by identity and version, returning availability, owner, authoritative status observation, content hash or integrity evidence, classification, effective time, retrieval time, and safe content or Artifact reference. It MUST distinguish unavailable, changed, unauthorized, corrupted, and unknown source state. Source content is untrusted until validated; source lookup failure MUST NOT silently elevate derived content.

## 19.5 Artifact Port

Requirement ID: `SPEC-0460-PORT-004`.

The Artifact Port MUST register or resolve stable references and verify ownership, existence, media type, size, content hash, integrity, classification, retention, and deletion state. Knowledge stores Artifact references, not provider locations or large binary content. Artifact deletion MUST be coordinated with Knowledge dependencies and MUST result in explicit unavailable provenance rather than stale success.

## 19.6 Approval Port

Requirement ID: `SPEC-0460-PORT-005`.

The Approval Port MUST request and inspect approval without exposing provider-specific state. Inspection MUST return Approval ID and version, decision, approver, target Candidate and content hash, allowed operation, scope, authority, classification, expiration, revocation, uses, and policy reference. Missing, expired, revoked, exhausted, mismatched, or unavailable approval MUST fail closed. Approval MUST never be inferred from an Event.

## 19.7 Context Port

Requirement ID: `SPEC-0460-PORT-006`.

The Context Port MUST accept governed retrieval items or references with exact source versions, provenance, authority, classification, lifecycle and conflict warnings, derived status, freshness, and omission metadata. It MAY return a Context Package reference for usage correlation. It MUST NOT permit the Knowledge Manager to mutate Context Packages or permit the Context Manager to reinterpret Memory as Knowledge authority.

## 19.8 Audit, Clock, Identity, and Transaction Ports

Requirement ID: `SPEC-0460-PORT-007`.

The Application Services require provider-neutral audit writing, abstract time, identity and authorization decisions, identifier generation, transaction or unit-of-work coordination, outbox and inbox persistence, and secret-pattern detection or redaction capability. Raw secret resolution is not a Knowledge use case and MUST NOT be required by Domain behavior.

All external Port contracts MUST define timeout, cancellation, idempotency, failure normalization, classification, observability, and retry safety. Cancellation of a Port call does not roll back an already committed Domain transition or proven external effect.

---

# 20. Provenance and Authority

Requirement ID: `SPEC-0460-GOV-001`.

Provenance MUST identify source type, stable source identity, version or observed time where available, location or reference, content hash where permitted, source authority observation, derivation and transformations, creator or transformer, classification, correlation, and retrieval time. AI derivation MUST additionally preserve model, invocation and Context Package references; Tool derivation MUST preserve Tool, Invocation, capability and evidence references.

Provenance proves lineage, not truth. Source deletion or unavailability MUST remain visible and MUST NOT erase provenance silently. A transformed summary MUST retain all material sources and disclose omissions.

Authority MUST identify level (`Authoritative`, `ApprovedDerived`, `VerifiedObservation`, `Advisory`, `Candidate`, `Disputed`, or `Unknown`), source, scope, effective period, rationale, approval and policy version. Authority expires or is revoked explicitly. Broader scope, changed derivation, or changed authority source requires new validation and approval. Security and governance policy outrank project instructions; authoritative project documents outrank derived summaries; Memory and AI suggestions remain lowest-precedence inputs.

---

# 21. Validation, Approval, and Human Authority

Requirement ID: `SPEC-0460-GOV-002`.

Structural validation MUST precede expensive source, Artifact, duplicate, conflict, or semantic validation. External content MUST be treated as untrusted and checked for integrity, malicious instruction, unsupported claim, secret or personal data, classification, scope, temporal applicability, and source contradiction.

Validation evidence MUST identify validator type, method, policy version, input Candidate and source versions, observations, result, reason codes, time, and evidence references. A changed Candidate, source, scope, classification, authority, conflict, approval, or material policy invalidates dependent validation and MUST force reevaluation.

Human approval is mandatory when policy requires authority grant, AI-derived authoritative use, project or organization instructions, security guidance, conflict authority decision, classification lowering, authoritative supersession or invalidation, organization-wide promotion, privileged deletion, or restoration. Automated policy MAY approve only explicitly low-risk, bounded categories under a Human-approved policy; the automation MUST be identified and audited, and it MUST NOT approve its own generated content.

---

# 22. Conflicts, Review, Supersession, and Invalidation

Requirement ID: `SPEC-0460-GOV-003`.

A conflict record MUST preserve every conflicting Entry and Version, statements or bounded evidence references, source authority, scope, temporal applicability, type, severity, detector, time, lifecycle, and resolution. Detection MUST never silently choose the highest search rank or latest timestamp. Critical unresolved conflict blocks publication and automated use.

Review MUST bind one Entry and Version and record source, authority, classification, conflict and applicability checks, reviewer, result, policy version, time, and next review. A passed deadline does not silently rewrite state, but retrieval eligibility MUST apply stale or review-due policy immediately and a coordinator SHOULD issue `StartKnowledgeReview`.

Supersession MUST identify replacement, reason, scope, effective time, actor, approval, and migration guidance. Historical Context remains bound to its historical Version. Invalidation MUST stop normal use immediately after commit, preserve evidence, trigger dependent review and projection removal, and notify affected coordination through Events without directly mutating Task or Workflow state.

---

# 23. Governed Retrieval and Derived Data

Requirement ID: `SPEC-0460-RET-001`.

Normal automated retrieval eligibility requires `Active`, one active Version, valid authorization and classification, matching scope and purpose, sufficient authority, applicable effective period, current-enough review, permitted retention, and no blocking conflict. `UnderReview` MAY be included only with an explicit warning and purpose policy. `Conflicted` MAY be returned for Human review with all relevant conflict context but MUST NOT guide automated action when blocking. `Deprecated` is historical or warning-only. `Superseded`, `Invalidated`, `Archived`, and `Deleted` are excluded by default.

Search, embeddings, chunks, normalized text, synonyms, ranking, relationships projections, popularity, quality, confidence, and retrieval observations are derived. They MUST preserve source Version and classification, remain project-isolated, be rebuildable, and never substitute for source content, provenance, authority, approval, or current lifecycle. External embedding is an external disclosure operation and requires applicable disclosure authorization; Local processing remains preferred.

An unindexed active Version remains valid and retrievable by authoritative ID or structured means. An indexed invalid Version remains ineligible. Before use, the Retrieval Service MUST defend against stale-index races by checking current lifecycle, active Version, classification, scope, authority, and conflict state.

---

# 24. Idempotency and Concurrency

## 24.1 Idempotency

Requirement ID: `SPEC-0460-CON-001`.

Creation, consolidation, approval request/observation, validation result recording, promotion, publication, conflict recording/resolution, review completion, supersession, invalidation, deletion, restoration, indexing, inbox processing, and usage/feedback recording MUST define idempotency.

An idempotency record MUST bind key, operation, target scope, payload hash, actor, result, status, external operation reference where applicable, and retention. An identical duplicate returns the prior result or `OperationStillRunning`. A materially different payload under the same key returns `KnowledgeIdempotencyConflict`. Expired idempotency state MUST NOT permit duplicate promotion, Version number, active Version, publication, deletion, or index resurrection; durable uniqueness constraints remain authoritative.

## 24.2 Optimistic Concurrency

Requirement ID: `SPEC-0460-CON-002`.

Every successful mutable Aggregate change increments its version. Expected-version mismatch returns the Aggregate-specific conflict and causes no mutation. Safe retry requires reload and complete revalidation of state, source, approval, authority, classification, conflict, and policy. Blind retry of a stale governance decision is prohibited.

## 24.3 Required Race Handling

Requirement ID: `SPEC-0460-CON-003`.

The implementation MUST safely handle:

* two reviewers approving different Candidate versions
* duplicate or competing Candidate promotion
* two new Versions selecting the same number
* two publications and the one-active-Version invariant
* publication racing with invalidation, deletion, classification change, or source revocation
* conflict resolution racing with supersession
* review confirmation racing with source change
* Memory expiry or deletion during Context construction
* Knowledge deletion or classification change during retrieval
* stale or out-of-order index update after removal
* rebuild racing with normal index updates

The first valid authoritative commit wins. Losing decisions MUST be reloaded and reevaluated. A retrieved or Context-bound immutable Version may remain historical evidence, but a new use MUST recheck eligibility when policy requires current Knowledge.

---

# 25. Persistence, Outbox, and Inbox

Requirement ID: `SPEC-0460-PER-001`.

Persistence MUST preserve all identities, Aggregate versions, immutable content Versions, active Version, lifecycle, provenance, source versions, authority, classification, validation, approval observations, conflicts, relationships, reviews, publications, supersession, retention, transitions, deletion/redaction evidence, promotion identity, correlation, and schema versions.

Aggregate state, transition history, Domain Events, and required outbox records MUST commit atomically. An outbox dispatcher MUST publish with stable Event identity, retry safely, expose lag and failures, and support dead-letter investigation. Publication failure MUST NOT roll back source state or cause duplicate Domain mutation.

Each Event consumer MUST persist an inbox or equivalent deduplication record with Event ID, handler identity/version, result, attempts, and classification-safe diagnostics. Inbox success and consumer-side projection effects SHOULD be atomic. A poison Event MUST be isolated without advancing an ordering checkpoint in a way that hides required earlier state.

Authoritative repositories MUST detect unsupported or corrupt records, fail closed, and never fabricate default provenance, authority, classification, active Version, or lifecycle. Backups and restore MUST preserve immutable IDs and versions and be validated before activation.

---

# 26. Index Failure, Rebuild, and Recovery

Requirement ID: `SPEC-0460-REC-001`.

Index generation MUST be monotonic per indexed source scope. Every projection MUST identify source Entry, Version, content hash, lifecycle, classification, scope, derivation version, and generation. Indexing outcomes are `Indexed`, `AlreadyCurrent`, `StaleRequestIgnored`, `RemovalApplied`, `PartiallyIndexed`, `RetryableFailure`, `PermanentFailure`, or `AccessDenied`.

On index failure:

* authoritative Knowledge remains unchanged
* failure and lag are visible
* safe retry reuses the same operation identity
* permanent failure enters operational review or dead letter
* governed ID and structured retrieval remain available where possible
* stale content MUST NOT be returned without warning and authoritative recheck

A rebuild MUST read authoritative eligible state, use a declared generation and policy snapshot, apply classification and project isolation, checkpoint progress, tolerate restart, and reconcile updates committed during the scan before activation. Activation MUST be atomic at the logical generation boundary or expose partial status. Rebuild MUST process tombstones and invalidated, superseded, and archived exclusions. An older rebuild MUST NOT overwrite a newer live update or deletion.

Requirement ID: `SPEC-0460-REC-002`.

After restart, coordinators MUST discover Candidates in active governance states, incomplete promotion records, Entries under review or due for review, pending outbox records, retryable inbox records, stale index generations, due Memory and Candidate expiry, and pending deletion cleanup. Recovery MUST load authoritative state, acquire coordination ownership where used, and issue explicit commands. Restart MUST NOT imply approval, promotion, publication, review success, source validity, index currency, or deletion completion.

If promotion status is uncertain, recovery MUST inspect the unique promotion record and target Entry/Version before retry. If deletion cleanup is partial, authoritative content remains unavailable and cleanup continues; restoration is prohibited until deletion mode and surviving content are known.

---

# 27. Retention, Privacy, Secrets, and Deletion

Requirement ID: `SPEC-0460-SEC-001`.

Memory and Candidate retention MUST be bounded. Active Knowledge follows governed project retention; historical and superseded Versions remain traceable subject to legal, privacy, security, and project policy. Audit retention MAY exceed content retention. Derived data MUST NOT outlive source content where policy prohibits it. Holds override ordinary expiry or deletion and MUST be checked before destructive mutation.

The system MUST minimize personal data, conversation history, prompts, private desktop content, sensitive Tool output, and source duplication. Restricted access and deletion MUST be purpose-limited and audited. Redacted summaries and stable references SHOULD be preferred over copying full sensitive sources.

Plaintext passwords, tokens, keys, credentials, and equivalent secrets MUST NOT appear in Memory, Candidates, Knowledge, Events, indexes, embeddings, Context retrieval results, logs, or ordinary audit details. Only a purpose-limited Secret Reference and non-secret metadata MAY be represented. Detection after ingestion MUST trigger immediate retrieval suppression, incident-safe redaction or deletion, index/cache cleanup, and mandatory audit without repeating the secret in diagnostics.

Deletion MUST coordinate authoritative content, permitted tombstone, Artifacts according to ownership, Memory and Candidates where independently eligible, search and embedding projections, caches, backups according to policy, provenance dependencies, and audit. Cleanup failure MUST remain visible. References to deleted content MUST report unavailable or tombstone state, never stale content.

---

# 28. Authorization, Classification, and Audit

Requirement ID: `SPEC-0460-SEC-002`.

All mutations require authenticated actor or trusted component identity, project and resource scope, operation permission, classification authority, and applicable approval. Stronger authorization is required for approval, publication, authority change, classification lowering, cross-project relationships, conflict resolution, supersession, invalidation, deletion, restoration, organization-wide promotion, external source import, manual index override, and restricted retrieval. Missing policy facts deny by default.

Classification applies independently to source, Candidate, Version, Event, Artifact, index, Context Item, audit, and diagnostics. Derived data MUST inherit the most restrictive material classification unless verified redaction and authorized reclassification are recorded. Classification lowering MUST create auditable evidence and, where material, a new Version. Authorization filtering MUST occur before ranking to prevent metadata and count leakage.

Requirement ID: `SPEC-0460-AUD-001`.

Audit is mandatory for authority grant or revocation, Candidate approval or policy auto-approval, publication, classification lowering, conflict resolution, authoritative supersession or invalidation, deletion, restoration, organization-wide promotion, external-source import, external embedding disclosure, manual index override, restricted access, retention override, and backup or recovery administration.

Audit MUST identify actor, action, target and exact version, purpose, before and after summaries, authorization decision, approval and policy references, source and evidence references, time, correlation, classification, and result. Audit records are separate from logs, integrity-protected, and content-minimized. If mandatory audit cannot be durably recorded, the privileged operation MUST fail before mutation unless an approved break-glass policy explicitly permits a separately recoverable audit path.

---

# 29. Errors

| Error                                  | Category                 | Retry rule |
| -------------------------------------- | ------------------------ | ---------- |
| `MemoryEntryNotFound`                  | NotFound                 | No, unless eventual creation is expected |
| `MemoryScopeViolation`                 | Authorization            | No |
| `MemoryExpired`                        | InvalidState             | No |
| `MemoryVersionConflict`                | Conflict                 | Reload and reevaluate |
| `KnowledgeCandidateNotFound`           | NotFound                 | No |
| `KnowledgeCandidateVersionConflict`    | Conflict                 | Reload and reevaluate |
| `KnowledgeCandidateInvalid`            | Validation               | After corrected input |
| `KnowledgeCandidateMissingProvenance`  | Validation               | After provenance supplied |
| `KnowledgeCandidateMissingAuthority`   | Policy                   | After authority decision |
| `KnowledgeCandidateConflict`           | Conflict                 | After governed resolution |
| `KnowledgeCandidateApprovalRequired`   | Approval                 | After valid approval |
| `KnowledgeCandidateNotPromotable`      | InvalidState             | No until state changes |
| `KnowledgeEntryNotFound`               | NotFound                 | No |
| `KnowledgeVersionNotFound`             | NotFound                 | No |
| `KnowledgeEntryVersionConflict`        | Conflict                 | Reload and reevaluate |
| `KnowledgeAuthorityInsufficient`       | Policy                   | No without new authority |
| `KnowledgeClassificationViolation`     | Classification           | No without clearance or governed reclassification |
| `KnowledgeConflictUnresolved`          | Conflict                 | After resolution |
| `KnowledgePublicationDenied`           | Policy                   | After facts change |
| `KnowledgeAlreadySuperseded`           | InvalidState             | No; use replacement |
| `KnowledgeInvalidated`                 | InvalidState             | No; historical query only |
| `KnowledgeArchived`                    | InvalidState             | After explicit restoration |
| `KnowledgeDeletionDenied`              | Authorization or Policy  | No without changed authority or hold |
| `KnowledgeSourceUnavailable`           | DependencyUnavailable    | Retry or review according to source state |
| `KnowledgeReviewRequired`              | Policy                   | After review |
| `KnowledgeIdempotencyConflict`         | Conflict                 | No with same key |
| `KnowledgeSearchUnavailable`           | DependencyUnavailable    | Retry or explicit fallback |
| `KnowledgeIndexStale`                  | ProjectionWithLag        | Rebuild/retry or authoritative fallback |
| `KnowledgeArtifactUnavailable`         | DependencyUnavailable    | Retry or review |
| `KnowledgeApprovalInvalid`             | Approval                 | Obtain current approval |
| `KnowledgeStorageUnavailable`          | DependencyUnavailable    | Retry safely |
| `KnowledgeTransactionFailed`           | InternalFailure          | Inspect transaction outcome before retry |
| `KnowledgeCorruptedState`              | InternalFailure          | Quarantine and recover; never return partial state |

Errors MUST include stable code, safe message, correlation, retryability, and protected detail reference where applicable. They MUST NOT expose secret values, unrestricted source content, personal data, provider diagnostics, internal schema, stack trace, index contents, or unauthorized existence metadata.

---

# 30. Observability

Requirement ID: `SPEC-0460-OBS-001`.

Operations SHOULD record classification-safe metrics and traces for command outcomes, validation reasons, approval wait, promotion and publication latency, review due and completion, conflict count, retrieval latency and exclusions, authoritative fallback, index lag and rebuild progress, outbox and inbox lag, expiry, deletion cleanup, concurrency conflicts, and recovery outcomes.

Telemetry MUST use stable bounded labels and MUST NOT include content, query text where sensitive, secret patterns, unrestricted IDs, personal data, embedding vectors, prompts, or full provenance. Logs and metrics are non-authoritative and cannot satisfy audit or transition-history requirements.

---

# 31. Acceptance Scenarios

## 31.1 Memory Is Non-Authoritative

Given an authorized Memory Scope and a valid AI-derived summary, when `CreateMemoryEntry` succeeds, then the Entry is `Active`, bounded by retention, labeled derived and non-authoritative, and emits `MemoryEntryCreated`; no Candidate, Entry, Version, approval, publication, or index authority is created automatically.

## 31.2 Memory Expiry During Retrieval

Given an Entry whose expiry passes during Context construction, when eligibility is rechecked, then the Entry is excluded, the Context omission is explicit, and expiry may be committed idempotently without corrupting the Context Package or returning stale Memory.

## 31.3 Candidate Missing Provenance

Given a Candidate without source identity, when validation runs, then the result is `MissingProvenance`, promotion and approval are blocked, evidence is retained, and no Knowledge Version is created.

## 31.4 Secret-Bearing Candidate

Given a Candidate containing a plaintext secret, when validation runs, then it is rejected or quarantined under incident policy, no secret appears in Events, logs, indexes, or errors, and audit-safe remediation is triggered.

## 31.5 Version-Bound Approval

Given approval for Candidate version 3, when the Candidate content or scope changes to version 4, then the prior approval is invalid, `ApproveKnowledgeCandidate` and promotion fail closed, and new validation and approval are required.

## 31.6 Promotion to New Entry

Given an approved current Candidate with valid provenance, authority, classification, sources, and no blocking conflict, when promotion succeeds, then exactly one Draft Entry and immutable Version are created, the Candidate becomes `Promoted`, promotion and outbox records commit consistently, and no index success is required.

## 31.7 Duplicate Promotion

Given a completed promotion, when the identical command is retried, then the original Entry and Version result is returned and no duplicate Version or Event business effect is created. A retry naming a different target returns `KnowledgeIdempotencyConflict`.

## 31.8 Publication and Index Failure

Given a valid unpublished Version, when publication commits and indexing fails, then the Entry has exactly one active Version and remains valid by authoritative retrieval, index lag is visible, retry is scheduled safely, and publication is not rolled back or duplicated.

## 31.9 Concurrent Publication and Invalidation

Given publication and invalidation against the same expected Entry version, when both race, then only one commits, the loser receives `KnowledgeEntryVersionConflict`, reloads and reevaluates, and invalidated Knowledge is never returned from a stale index as eligible.

## 31.10 Conflict Handling

Given two credible contradictory Versions, when conflict is recorded, then both sources remain visible, the Entry becomes `Conflicted` when policy says blocking, publication and automated use are denied, and search ranking does not choose authority. Resolution requires the configured Human or governed policy authority.

## 31.11 Review and Source Change

Given an Entry under review and a changed source version, when confirmation is attempted using the old source observation, then confirmation is rejected as stale, review remains unresolved, and a new Version or other review outcome is required.

## 31.12 Supersession

Given an active Entry and approved replacement, when supersession succeeds, then replacement identity and migration guidance are recorded, old Versions remain historically readable, normal retrieval prefers the replacement, and historical Context still resolves its exact old Version.

## 31.13 Invalidation

Given evidence that active guidance is unsafe, when an authorized invalidation succeeds, then normal retrieval stops immediately, dependent review and index/cache removal are requested, audit and evidence remain, and AI cannot reverse the decision.

## 31.14 Deletion and Cleanup Failure

Given privileged deletion with no hold, when authoritative deletion commits but index cleanup fails, then the tombstone remains authoritative, retrieval denies content despite stale projection, cleanup remains pending and observable, and no restoration occurs until surviving state is verified.

## 31.15 Archived Restoration

Given an archived Entry with intact content and authorization, when restoration succeeds, then it enters `UnderReview`, prior publication and archive history remain, and normal authoritative retrieval remains disabled until explicit confirmation or republication.

## 31.16 Governed Search

Given search hits across projects and classifications, when an authorized project-scoped request is evaluated, then unauthorized hits are filtered before ranking, each returned hit resolves to its current eligible active Version, authority and provenance are visible, and scores are labeled non-authoritative.

## 31.17 Rebuild Ordering

Given an index rebuild scanning Version 4 while Version 5 is published and Version 4 is invalidated, when rebuild activation occurs, then generation reconciliation prevents Version 4 from becoming eligible and the projection converges to authoritative Version 5 or reports partial/stale status.

## 31.18 Restart During Promotion

Given a crash after a promotion reservation but before completion is reported, when recovery starts, then it inspects Candidate, unique promotion record, Entry, Version, outbox, and transaction outcome before retry and resolves to exactly one promotion or an explicit recoverable failure.

## 31.19 Human Authority

Given model output recommending authority, conflict resolution, classification lowering, invalidation, or deletion, when no authorized Human or approved policy decision exists, then the protected command is denied and the recommendation remains non-authoritative evidence only.

## 31.20 Outbox and Inbox Redelivery

Given duplicate and out-of-order publication, invalidation, and deletion Events, when consumers process them, then inbox deduplication and source generation checks prevent duplicate effects and content resurrection, while authoritative state remains unchanged by transport behavior.

---

# 32. Test Requirements

Requirement ID: `SPEC-0460-TST-001`.

The implementation MUST provide:

* Domain tests for every listed state, allowed transition, rejected transition, invariant, policy decision, immutable Version, one-active-Version rule, authority rule, conflict rule, and non-authoritative Memory rule
* Application Service tests for authorization, approval, source and Artifact validation, command ordering, transaction boundaries, audit, timeout, cancellation, Port failure normalization, and recovery
* command contract tests for every Memory, Candidate, and Knowledge command family member
* query tests for every Domain query family, pagination, freshness, warnings, historical access, non-disclosure, and authoritative recheck
* Event tests for every family member, envelope, schema version, classification, outbox atomicity, duplicate delivery, ordering, replay, and secret exclusion
* persistence tests for round trip, immutable history, unsupported/corrupt state, unique promotion, unique Version number, one active Version, optimistic concurrency, tombstones, backup, and restore validation
* index and search adapter tests for classification isolation, pre-ranking authorization, stale detection, deletion/invalidation suppression, idempotent upsert/removal, rebuild, generation races, partial failure, and provider error normalization
* security tests for cross-project denial, restricted retrieval, secret handling, Human authority, approval binding, classification lowering, external embedding disclosure, deletion, restoration, and audit failure
* architecture tests proving Domain and Application code do not depend on concrete database, search, embedding, provider, Artifact, Approval, Context, Tool, or Event implementations
* end-to-end acceptance tests covering Section 31

Tests MUST verify that index or embedding presence never grants authority and that index loss never destroys authoritative Knowledge.

---

# 33. Migration and Compatibility

Requirement ID: `SPEC-0460-MIG-001`.

Migrations MUST preserve Memory Scope and Entry IDs, Candidate IDs and lifecycle, Entry and Version IDs, monotonic numbers, active Version, immutable content hashes, provenance and transformation meaning, source versions, authority levels and scope, classification, approval binding, conflicts, reviews, relationships, publications, supersession, invalidation, retention, tombstones, transitions, idempotency, promotion records, outbox and inbox state, and schema versions.

A migration MUST be versioned, repeatable or safely resumable, validated before activation, and recoverable from partial failure. Destructive migration requires verified backup and explicit authority. Partial migrated state MUST NOT become active. Reindexing and embedding regeneration are derived-data migrations and MUST NOT rewrite Domain state or historical provenance.

Requirement ID: `SPEC-0460-CMP-001`.

A change is breaking when it changes the meaning or allowed transitions of Memory, Candidate, Entry, or Version states; Knowledge Type; authority level; classification; relationship or conflict type; command precondition; query eligibility; Event meaning; approval binding; provenance; retention; idempotency; one-active-Version rule; or Human authority.

Compatible Event and persisted-record evolution MUST preserve old required fields and semantic interpretation or provide explicit up-conversion. Unknown enum values and unsupported schema versions MUST fail safely rather than map to a more permissive meaning. Historical records MUST retain the policy and schema semantics under which they were created. API aliases, provider schemas, and concrete migrations are downstream concerns and MUST NOT weaken this Specification.

---

# 34. Implementation Readiness Checklist

Before implementation is accepted, reviewers MUST verify:

* all three Aggregate families remain distinct
* Memory is non-authoritative and has no automatic promotion path
* Candidate validation, authority, approval, promotion, and publication are explicit
* Knowledge Versions are immutable and one active Version is enforced
* every Domain command, query, and Event family has a mapped contract and requirement ID
* provenance, source versions, authority, classification, effective time, conflict, review, and retention are preserved
* AI, Tools, Events, search, embeddings, ranking, usage, and feedback cannot grant authority
* retrieval rechecks authoritative state and exposes warnings and freshness
* Repository, Search, Index, Source, Artifact, Approval, Context, audit, outbox, and inbox boundaries are provider-neutral
* idempotency and concurrency races cannot duplicate promotion, publication, active Versions, or deletion effects
* index failure and rebuild cannot mutate or resurrect authoritative Knowledge
* privacy, secret exclusion, Human authority, deletion, restoration, and audit are testable
* no concrete database, search provider, schema, endpoint, or API is selected

---

# 35. Requirement Summary

| Category                | Requirement range or IDs |
| ----------------------- | ------------------------ |
| Aggregates              | `SPEC-0460-AGG-001` through `SPEC-0460-AGG-004` |
| Invariants              | `SPEC-0460-INV-001` |
| States                  | `SPEC-0460-STATE-001` through `SPEC-0460-STATE-003` |
| Application Services    | `SPEC-0460-APP-001` through `SPEC-0460-APP-004` |
| Common Commands         | `SPEC-0460-CMD-000` |
| Memory Commands         | `SPEC-0460-MEM-001` through `SPEC-0460-MEM-009` |
| Candidate Commands      | `SPEC-0460-CAN-001` through `SPEC-0460-CAN-013` |
| Knowledge Commands      | `SPEC-0460-KNW-001` through `SPEC-0460-KNW-020` |
| Transactions            | `SPEC-0460-TXN-001` |
| Queries                 | `SPEC-0460-QRY-000` through `SPEC-0460-QRY-005` |
| Events                  | `SPEC-0460-EVT-001` through `SPEC-0460-EVT-005` |
| Policies                | `SPEC-0460-POL-001` through `SPEC-0460-POL-009` |
| Repositories            | `SPEC-0460-REP-001` through `SPEC-0460-REP-004` |
| Integration Ports       | `SPEC-0460-PORT-001` through `SPEC-0460-PORT-007` |
| Governance              | `SPEC-0460-GOV-001` through `SPEC-0460-GOV-003` |
| Retrieval               | `SPEC-0460-RET-001` |
| Concurrency             | `SPEC-0460-CON-001` through `SPEC-0460-CON-003` |
| Persistence             | `SPEC-0460-PER-001` |
| Recovery                | `SPEC-0460-REC-001` through `SPEC-0460-REC-002` |
| Security and Audit      | `SPEC-0460-SEC-001`, `SPEC-0460-SEC-002`, `SPEC-0460-AUD-001` |
| Observability           | `SPEC-0460-OBS-001` |
| Tests                   | `SPEC-0460-TST-001` |
| Migration/Compatibility | `SPEC-0460-MIG-001`, `SPEC-0460-CMP-001` |

---

# 36. References

* `AGENTS.md`
* `Agent09_Custom_GPT_Handoff.md`
* `docs/02-architecture/0200-ArchitectureOverview.md`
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
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/04-Specification/0420-WorkflowSpecification.md`
* `docs/04-Specification/0430-ExecutionSpecification.md`
* `docs/04-Specification/0440-ToolSpecification.md`
* `docs/04-Specification/0450-AgentSpecification.md`
