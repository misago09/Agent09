# 0470-EventSpecification.md

---

# Document Metadata

| Field                 | Value                                                                                                                                                                     |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document              | Event Specification                                                                                                                                                       |
| Document ID           | SPEC-0470                                                                                                                                                                 |
| Version               | 1.0.0                                                                                                                                                                     |
| Status                | Draft                                                                                                                                                                     |
| Owner                 | Agent09 Specification Team                                                                                                                                                |
| Primary Domain Source | `docs/03-Domain/0370-EventModel.md`                                                                                                                                        |
| Depends On            | `AGENTS.md`, `docs/04-Specification/0400-SpecificationOverview.md`, Architecture documents `0210`-`0290`, Domain documents `0300`-`0370`, Specifications `0410`-`0460` |
| Last Updated          | 2026-07-30                                                                                                                                                                |

---

# 1. Purpose

This document defines implementation-ready behavioral contracts for the Agent09 Event subsystem. It specifies Event categories, envelopes, production, durable publication, subscriptions, delivery, schema governance, replay, projections, external ingestion, audit separation, security, Ports, errors, compatibility, and verification.

An Event is an immutable fact that has already occurred. An Event is never a command, request, permission, approval, retry directive, or authority grant. A subscriber MAY react by issuing a separately authorized command, but MUST revalidate current state and authority first.

---

# 2. Scope

This Specification covers:

* Domain, Integration, Audit, Operational, Projection, and External Events
* canonical Event Envelope and payload contracts
* transactional state and outbox persistence
* publisher ownership, leases, attempts, retries, and recovery
* subscribers, subscriptions, inboxes, and business idempotency
* at-least-once delivery and exactly-once business effects
* ordering, gaps, duplicates, late Events, and concurrency
* schema catalog, versions, compatibility, and transformers
* replay, dead-letter resolution, and projection rebuild
* external Event authentication, validation, normalization, and ingestion
* audit and operational separation
* commands, queries, read models, Ports, errors, tests, and migration

---

# 3. Non-Goals

This document does not select a transport, broker, queue, Event Store product, schema registry product, database, serialization format, content encoding, topic syntax, partition key, retry duration, retention duration, signature algorithm, observability vendor, or deployment topology. Adapters MUST keep transport, serialization, and vendor types outside Domain and Application contracts.

Full Event Sourcing is not required. State-based and explicitly Event-sourced Aggregates are both permitted when they preserve the contracts in this document.

---

# 4. Traceability

## 4.1 Primary Source

* `docs/03-Domain/0370-EventModel.md`

## 4.2 Architecture and Domain Sources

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

## 4.3 Specification Sources

* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/04-Specification/0420-WorkflowSpecification.md`
* `docs/04-Specification/0430-ExecutionSpecification.md`
* `docs/04-Specification/0440-ToolSpecification.md`
* `docs/04-Specification/0450-AgentSpecification.md`
* `docs/04-Specification/0460-KnowledgeSpecification.md`

---

# 5. Normative Language

`MUST`, `MUST NOT`, `SHOULD`, `SHOULD NOT`, and `MAY` are normative. Event type and state labels are case-sensitive. Provider-neutral means no transport, serialization, storage, or vendor SDK type crosses the Domain or Application boundary.

---

# 6. Core Invariants

Requirement ID: `SPEC-0470-INV-001`.

1. Every Event MUST represent a completed fact or observation in past tense.
2. An Event MUST NOT command work or grant permission, approval, retry, cancellation, disclosure, Tool use, result acceptance, or state-transition authority.
3. Every durable Event MUST have a stable unique Event ID, explicit owner, category, schema version, source version where applicable, correlation, classification, and immutable payload.
4. Redelivery, retry, transport conversion, archival, and replay MUST preserve Event identity and meaning.
5. Duplicate Event IDs with conflicting semantic content MUST be rejected as integrity defects.
6. Secret values MUST NOT appear in Event payloads or ordinary Event metadata.
7. Domain state and required outbox records MUST be committed atomically.
8. Subscribers MUST assume duplicate and out-of-order delivery.
9. Unsupported semantics MUST NOT be guessed.
10. Replay MUST NOT create new Domain facts or new authority.
11. Projection state MUST remain non-authoritative and rebuildable.
12. Human authority MUST remain final and MUST NOT be inferred from an Event.

---

# 7. Event Categories

Requirement ID: `SPEC-0470-CAT-001`.

| Category | Contract |
| -------- | -------- |
| Domain Event | Aggregate-owned fact created by an accepted Domain mutation; immutable, provider-neutral, and version-aligned with its source Aggregate. |
| Integration Event | Deliberately minimized, versioned fact published across component or process boundaries with traceable source Events. |
| Audit Event | Governance or security evidence recorded at the authoritative decision or action boundary with actor, purpose, target, and stronger protection. |
| Operational Event | Runtime or infrastructure observation that MUST NOT directly mutate Domain state or substitute for Domain truth. |
| Projection Event | Selected, non-authoritative fact used to update a derived read model. |
| External Event | Normalized, untrusted external observation accepted only after source, integrity, schema, scope, replay, and classification validation. |

One fact MAY produce records in more than one category, but category identity, ownership, retention, access, and derivation MUST remain explicit. Audit and Operational Events MUST NOT be used as substitutes for required Domain Events.

---

# 8. Canonical Event Envelope

Requirement ID: `SPEC-0470-EVT-001`.

Every durable Event MUST use the following logical envelope. Physical field names and representation are out of scope.

| Field | Required | Contract |
| ----- | -------- | -------- |
| Event ID | Yes | Opaque, globally unique in Agent09 Event scope, immutable, and stable across delivery and replay. |
| Event Type | Yes | Stable semantic past-tense fact name; not a route or destination. |
| Event Schema Version | Yes | Contract version independent of Aggregate, API, document, Tool, model, and deployment versions. |
| Event Category | Yes | One category from Section 7. |
| Source Domain | Yes | Logical owning Domain or normalized external boundary. |
| Source Aggregate Type | Domain-derived Events | Owning Aggregate type. |
| Source Aggregate ID | Domain-derived Events | Opaque owner identity. |
| Source Aggregate Version | Domain-derived Events | Monotonic resulting source version associated with the fact. |
| Occurred At | Yes | Absolute time at which the fact occurred. |
| Recorded At | Yes | Absolute time at which Agent09 durably recorded it. |
| Actor Identity | When attributable; mandatory for Audit | Human or service actor that caused the originating action; minimized. |
| Component Identity | Yes | Component that recorded the Event; does not replace ownership. |
| Correlation ID | Yes | Stable broader activity identity containing no sensitive data. |
| Causation ID | When known | Immediate Command, Event, approval, external Event, or administrative action identity; explicit absence otherwise. |
| Project ID | When project-scoped | Authorization, routing, retention, and isolation scope. |
| Classification | Yes | Explicit classification at least as restrictive as material sources. |
| Trace Context | Optional | Allowlisted operational context; never authority. |
| Payload Content Type | Optional | Logical content contract marker, not a mandated serialization choice. |
| Payload | Yes | Immutable, bounded, schema-valid fact data. |
| Derivation | Derived Events | Source Event IDs and transformer or derivation version. |
| Replay Context | Replay delivery only | Replay ID and mode outside original Event semantics. |

Published At, Received At, and Processed At are delivery metadata and MUST NOT replace Occurred At or Recorded At. Payloads MUST use IDs, summaries, hashes, and classified references for large or sensitive content. Full source files, prompts, screenshots, raw Tool output, credentials, and unrestricted paths MUST NOT be embedded.

Audit Events additionally MUST identify Audit Record ID, authenticated actor context, authorization decision, action, target, purpose, and relevant approval. Before/after summaries and tamper-evidence metadata MUST be included when policy requires.

---

# 9. Event Identity, Time, and Immutability

Requirement ID: `SPEC-0470-EVT-002`.

Event ID MUST NOT be used as a sequence number. Source Aggregate Version MUST be monotonic and MUST identify the resulting Aggregate version unless the catalog documents a justified alternative. Event Schema Version MUST be independent.

Occurred At, Recorded At, Published At, Received At, and Processed At MUST remain distinguishable absolute timestamps. Replay and transformation MUST preserve original Occurred At. Timestamp order MUST NOT be treated as proof of causality.

Recorded Events MUST NOT be edited. Corrections MUST use a corrective or supersession Event, redaction record, governed transformer, projection repair, or authoritative rebuild while preserving the relationship to the original.

---

# 10. Production and Atomic Persistence

Requirement ID: `SPEC-0470-OUT-001`.

For an accepted source mutation, the Application Service MUST:

1. authenticate and authorize the command;
2. validate idempotency, current state, expected version, classification, and policy;
3. invoke the owning Aggregate without external I/O;
4. apply the mutation and increment the Aggregate version;
5. create each Domain Event from the authoritative postcondition;
6. atomically persist state, transition history, Domain Events, and required outbox records;
7. invoke external publication only after commit.

An invalid, denied, stale, or failed mutation MUST produce no success fact. A persistence failure MUST leave neither the new source state nor its required outbox record committed. A publication failure after commit MUST NOT roll back Domain state.

One logical Domain Event MUST map to one logical outbox record per publication contract. The outbox Event Envelope is immutable; only delivery metadata MAY change.

---

# 11. Outbox Contract

Requirement ID: `SPEC-0470-OUT-002`.

An outbox record MUST preserve Outbox Record ID, Event Envelope, source transaction reference, destination policy reference, classification, creation time, version, publication state, attempt count, due time, publication evidence, and failure history.

Allowed states are `Pending`, `Publishing`, `Published`, `RetryPending`, `Failed`, `DeadLettered`, and `Archived`.

| Current | Command | Allowed next state | Invalid-state error |
| ------- | ------- | ------------------ | ------------------- |
| none | `RecordOutboxEvent` | `Pending` | `EventOutboxAlreadyExists` |
| `Pending`, `RetryPending` | `PublishOutboxEvent` | `Publishing` | `EventOutboxNotPublishable` |
| `Publishing` | `MarkOutboxPublished` | `Published` | `EventOutboxInvalidState` |
| `Publishing` | `ScheduleOutboxRetry` | `RetryPending` | `EventOutboxRetryNotAllowed` |
| `Publishing` | `MarkOutboxFailed` | `Failed` | `EventOutboxInvalidState` |
| `Publishing`, `Failed` | `DeadLetterOutboxEvent` | `DeadLettered` | `EventOutboxDeadLetterNotAllowed` |
| `Published`, `DeadLettered` | `ArchiveOutboxEvent` | `Archived` | `EventOutboxArchiveNotAllowed` |

An Unknown publish outcome remains `Publishing` until reconciliation supplies evidence for `MarkOutboxPublished`, or retry policy authorizes `ScheduleOutboxRetry`; it MUST NOT implicitly transition. Transitions MUST enforce expected outbox version. Attempt numbers MUST be monotonic. Dead-lettering MUST atomically create an `Open` dead-letter record and preserve the Event.

---

# 12. Publisher Contract

Requirement ID: `SPEC-0470-PUB-001`.

A publisher MUST load due records, acquire a bounded ownership lease, validate route and classification, begin a durable attempt, map the canonical envelope through an adapter, publish, and durably record the normalized result. It MUST NOT alter Event meaning or payload to make publication succeed.

A lease MUST identify record, owner instance, lease ID, acquisition, expiry, and renewal. Lease acquisition and renewal MUST use compare-and-set or equivalent concurrency control. Only the current lease holder MAY begin or finalize its attempt. Lease expiry prevents further owner actions but does not prove whether publication occurred.

Publisher restart MUST recover `Pending`, due `RetryPending`, and abandoned `Publishing` records. It MUST preserve Event ID and use the same publication idempotency identity where supported. It MUST reconcile existing publication evidence before knowingly creating another publication attempt.

---

# 13. Unknown Publish Outcome

Requirement ID: `SPEC-0470-PUB-002`.

A timeout, connection loss, process crash, lost acknowledgement, or lease expiry after dispatch creates an `Unknown` publication outcome. The implementation MUST NOT assert non-publication. It MUST:

* preserve the attempt and uncertainty evidence;
* query publication status by stable identity when the Publication Port supports it;
* otherwise safely republish the same Event ID under at-least-once assumptions;
* never create a new Domain Event to represent the same fact;
* rely on subscriber deduplication for duplicate delivery;
* alert or dead-letter only according to explicit policy.

`Published` requires acknowledgement or verified publication evidence matching Event ID and attempt. Unknown is not a terminal failure category.

---

# 14. Integration Event Derivation and Routing

Requirement ID: `SPEC-0470-INT-001`.

An Integration Event MAY be the Domain Event, a minimized projection, a composition, or a boundary-specific contract. Derivation MUST record source Event IDs, transformation version, resulting Event ID, destination contract, and classification decision. It MUST preserve provenance and MUST NOT introduce authority or provider internals.

Routing MAY evaluate category, type, source Domain, project, classification, destination, consumer group, environment, and region. Unauthorized, cross-project, or classification-incompatible routes MUST be denied. Route changes MUST NOT alter Event identity or semantic payload.

---

# 15. Subscriber and Subscription Contract

Requirement ID: `SPEC-0470-SUB-001`.

Every subscriber MUST have stable Subscriber ID, component identity, explicit Subscription ID, accepted Event types and schema versions, project scope, classification clearance, processing policy, retry policy, and dead-letter policy.

Subscriptions MUST be authorized, cataloged, version-aware, and deny by default. Wildcards and sensitive Event families require explicit governance. Disabling a subscription prevents new processing but MUST preserve inbox history and positions.

Before processing, the subscriber MUST validate envelope completeness, identity, type, schema, payload, source, project, classification, subscription, integrity evidence where required, replay context, and duplicate status. An Event does not permit the subscriber to mutate a source Aggregate directly.

---

# 16. Inbox and Processing Contract

Requirement ID: `SPEC-0470-INB-001`.

An inbox record MUST preserve Subscriber ID, Subscription ID, Event ID, Event Type, schema version, received time, version, state, attempt count, due time, processed time, result, failure history, classification, source position, and replay context.

Allowed states are `Received`, `Validating`, `Validated`, `Processing`, `Processed`, `RetryPending`, `Rejected`, `Failed`, `DeadLettered`, and `Archived`.

| Current | Command | Allowed next state | Invalid-state error |
| ------- | ------- | ------------------ | ------------------- |
| none | `ReceiveIntegrationEvent` | `Received` | `EventInboxDuplicateConflict` |
| `Received`, `RetryPending` with validation resume phase | `ValidateInboxEvent` | `Validating` | `EventInboxValidationNotAllowed` |
| `Validating` | `MarkInboxValidated` | `Validated` | `EventInboxInvalidState` |
| `Validated`, `RetryPending` with processing resume phase | `ProcessInboxEvent` | `Processing` | `EventInboxProcessingNotAllowed` |
| `Processing` | `MarkInboxProcessed` | `Processed` | `EventInboxInvalidState` |
| `Validating`, `Processing` | `ScheduleInboxRetry` | `RetryPending` | `EventInboxRetryNotAllowed` |
| `Validating` | `RejectInboxEvent` | `Rejected` | `EventInboxRejectNotAllowed` |
| `Validating`, `Processing` | `MarkInboxFailed` | `Failed` | `EventInboxInvalidState` |
| `Failed` | `DeadLetterInboxEvent` | `DeadLettered` | `EventInboxDeadLetterNotAllowed` |
| `Processed`, `Rejected`, `DeadLettered` | `ArchiveInboxEvent` | `Archived` | `EventInboxArchiveNotAllowed` |

`ScheduleInboxRetry` MUST persist whether retry resumes validation or processing. `DeadLetterInboxEvent` MUST atomically create an `Open` dead-letter record. Every transition MUST enforce expected inbox version and current processing lease where applicable.

Subscriber ID plus Event ID plus normal-or-replay processing context MUST uniquely identify logical processing. Duplicate identical delivery MUST return the compatible prior result without repeating accepted side effects. Conflicting content for the same Event ID MUST be rejected and raised as an integrity incident.

The inbox claim MUST use an expected version and bounded lease or equivalent exclusive ownership. A stale worker MUST NOT finalize processing after lease loss. On restart, abandoned `Validating` or `Processing` work MUST be recovered without assuming side effects did not occur.

Where a subscriber changes local state or creates an outgoing command, inbox completion, local business mutation, command idempotency record, and resulting outbox record SHOULD be atomic. If atomicity across a required external effect is impossible, durable intent and stable idempotency identity MUST precede the effect.

---

# 17. Delivery and Exactly-Once Business Effects

Requirement ID: `SPEC-0470-DEL-001`.

At-least-once delivery is the baseline. Duplicate, delayed, late, replayed, and out-of-order Events MUST be expected. Acknowledgement MUST occur only after the subscriber's durable completion policy is satisfied.

Transport claims of exactly-once delivery MUST NOT be interpreted as exactly-once Domain behavior. Exactly-once business effect MUST be designed using the appropriate combination of:

* Subscriber ID and Event ID inbox uniqueness;
* a stable business idempotency key derived from subscriber, Event, purpose, and target;
* expected Aggregate version and current-state revalidation;
* unique accepted-result or operation identity;
* conditional writes and conflict detection;
* atomic local mutation and outbox persistence;
* status reconciliation before repeating uncertain external effects.

A duplicate Event MUST NOT duplicate commands, dispatches, approvals, disclosure, retries, notifications requiring uniqueness, projection increments, or accepted results.

---

# 18. Ordering, Gaps, and Late Events

Requirement ID: `SPEC-0470-ORD-001`.

Global total ordering MUST NOT be assumed. Aggregate ordering uses Source Aggregate Version. Partition and causal order are delivery observations only. Causation ID, correlation ID, source version, timestamps, and references MAY reconstruct causal relationships but timestamp alone is insufficient.

For each ordered source stream, a subscriber MUST declare one of: strict contiguous, gap-tolerant commutative, latest-version, or unordered processing. On a higher-than-expected source version, strict consumers MUST persist the gap, pause that source, request missing Events, query authoritative state, or rebuild. They MUST NOT invent state. On an older version, consumers MUST apply only if commutative and safe, otherwise retain it as history, ignore an already represented fact, or rebuild.

A duplicate source Aggregate ID and version with conflicting Event content MUST be rejected. Commands issued in response to any late Event MUST reload and revalidate current Aggregate state.

---

# 19. Retry, Poison Events, and Dead Letters

Requirement ID: `SPEC-0470-DLQ-001`.

Retries MUST preserve the original Event and monotonic attempt history. Authorization denial, classification violation, integrity failure, unsupported semantics without an approved transformer, and deterministic invalid payload are non-transient. Retry exhaustion MUST be explicit and observable.

A dead-letter record MUST preserve Dead-Letter ID, original envelope, outbox or subscriber identity, subscription, complete failure history, first and last failure times, count, classification, resolution state, operator notes, and replay reference. States are `Open`, `Investigating`, `Corrected`, `Replaying`, `Resolved`, `Discarded`, and `Archived`.

| Current | Command | Allowed next state | Invalid-state error |
| ------- | ------- | ------------------ | ------------------- |
| `Open` | `StartDeadLetterInvestigation` | `Investigating` | `EventDeadLetterInvestigationNotAllowed` |
| `Investigating` | `MarkDeadLetterCorrected` | `Corrected` | `EventDeadLetterCorrectionNotAllowed` |
| `Corrected` | `ReplayDeadLetter` | `Replaying` | `EventDeadLetterReplayNotAllowed` |
| `Investigating`, `Corrected`, `Replaying` | `ResolveDeadLetter` | `Resolved` | `EventDeadLetterResolutionNotAllowed` |
| `Replaying` | `MarkDeadLetterReplayFailed` | `Corrected` | `EventDeadLetterInvalidState` |
| `Open`, `Investigating`, `Corrected` | `DiscardDeadLetter` | `Discarded` | `EventDeadLetterDiscardNotAllowed` |
| `Resolved`, `Discarded` | `ArchiveDeadLetter` | `Archived` | `EventDeadLetterArchiveNotAllowed` |

Creation of an `Open` dead-letter record is owned by `DeadLetterOutboxEvent` or `DeadLetterInboxEvent`. Correction MUST NOT edit the original Event. Replay MUST create a separate processing record. Discard requires explicit Human or delegated administrative authority, rationale, audit, and compliance with retention or legal holds.

---

# 20. Schema Catalog and Versioning

Requirement ID: `SPEC-0470-SCH-001`.

Every published Integration Event and every durable Event accepted for replay MUST have a catalog entry containing Event Type, semantic description, owner, category, source Aggregate, schema versions, required and optional fields, field meanings, defaults, enum handling, classification rules, consumers, retention, deprecation, compatibility status, and transformer references.

Schema versions MUST use `MAJOR.MINOR.PATCH` with three non-negative numeric components, consistent with `GOV-0030` (`docs/00-Governance/0030-VersioningPolicy.md`). A MAJOR increment denotes a breaking representation contract, and a MINOR increment denotes a verified backward-compatible additive change. PATCH is used only for a backward-compatible schema correction that changes neither Event meaning nor required consumer behavior; editorial catalog changes that do not alter the schema do not increment the Event schema version. Every persisted Event retains its original complete schema version.

Compatible changes MAY add optional fields with explicit default semantics or metadata that old consumers safely ignore. Adding enum values is compatible only when consumers safely preserve or reject unknown values. Removing, renaming, changing meaning, units, identifier semantics, classification semantics, ordering assumptions, required nullability, or Event Type meaning is breaking.

Catalog governance MUST prevent publication of an unregistered version, silent semantic reuse, silent classification lowering, and deprecation before the approved consumer window. The catalog is descriptive governance and MUST NOT replace runtime validation.

---

# 21. Transformer Contract

Requirement ID: `SPEC-0470-SCH-002`.

An approved transformer MUST identify transformer ID and version, source and target Event Type and schema version, omitted and derived fields, defaults, assumptions, provenance, and classification effect. It MUST be deterministic for identical inputs where practical, preserve original identity and occurred time in provenance, introduce no secrets, and never silently lower classification.

A transformed representation MUST be distinguishable from the immutable original. Unsupported conversion, unknown unsafe enum, missing semantic data, or classification incompatibility MUST fail explicitly. Down-conversion MUST NOT fabricate unavailable facts. Transformer chains MUST be bounded, cataloged, and compatibility-tested.

---

# 22. Replay Contract

Requirement ID: `SPEC-0470-RPL-001`.

A Replay Context MUST define Replay ID, purpose, Event range or source positions, type filters, project scope, target subscriber or projection, mode, actor, approval when required, dry-run status, creation time, state, checkpoint, and outcome.

Modes are `ProjectionOnly`, `DryRun`, `Validation`, `SubscriberRecovery`, `FullAuthorizedReplay`, and `MigrationTest`. Normal and replay delivery MUST be distinguishable without mutating the original Event.

Replay states are `Created`, `Running`, `Paused`, `Completed`, `Failed`, and `Archived`.

| Current | Command | Allowed next state | Invalid-state error |
| ------- | ------- | ------------------ | ------------------- |
| none | `CreateReplay` | `Created` | `EventReplayAlreadyExists` |
| `Created` | `StartReplay` | `Running` | `EventReplayStartNotAllowed` |
| `Running` | `PauseReplay` | `Paused` | `EventReplayPauseNotAllowed` |
| `Paused` | `ResumeReplay` | `Running` | `EventReplayResumeNotAllowed` |
| `Running` | `CompleteReplay` | `Completed` | `EventReplayCompletionNotAllowed` |
| `Created`, `Running`, `Paused` | `FailReplay` | `Failed` | `EventReplayFailNotAllowed` |
| `Completed`, `Failed` | `ArchiveReplay` | `Archived` | `EventReplayArchiveNotAllowed` |

Every transition MUST enforce expected Replay Context version and current worker lease where applicable. Restart recovery MUST resume only from a durable checkpoint through `StartReplay` for `Created` or `ResumeReplay` for `Paused`; abandoned `Running` ownership MUST first be fenced and transitioned through `PauseReplay` or `FailReplay` under recovery policy.

Replay MUST preserve Event ID, occurred time, source version, correlation, causation, classification, and source order where available. Side effects and command issuance MUST be disabled by default. `FullAuthorizedReplay` requires explicit Human-governed authority, a side-effect policy, target-scoped idempotency, preview or dry run where required, and audit.

Replay processing MAY rebuild derived state or recover a missed business effect, but replay itself MUST create no new Domain facts. Any separately authorized command that discovers a genuinely new current fact follows its normal command contract and MUST be distinguishable from replay.

---

# 23. Projection Rebuild

Requirement ID: `SPEC-0470-PRJ-001`.

A Projection Generation has states `Creating`, `Replaying`, `Validating`, `Ready`, `Active`, `Failed`, `Superseded`, and `Archived`. A rebuild MUST use the following command-owned state machine. Failure MUST leave the prior active generation unchanged.

| Current | Command | Allowed next state | Invalid-state error |
| ------- | ------- | ------------------ | ------------------- |
| none | `CreateProjectionGeneration` | `Creating` | `EventProjectionAlreadyExists` |
| `Creating` | `StartProjectionReplay` | `Replaying` | `EventProjectionReplayNotAllowed` |
| `Replaying` | `StartProjectionValidation` | `Validating` | `EventProjectionValidationNotAllowed` |
| `Validating` | `MarkProjectionReady` | `Ready` | `EventProjectionReadyNotAllowed` |
| `Creating`, `Replaying`, `Validating`, `Ready` | `FailProjectionGeneration` | `Failed` | `EventProjectionFailNotAllowed` |
| `Ready` | `ActivateProjectionGeneration` | `Active` | `EventProjectionActivationNotAllowed` |
| `Active` | `SupersedeProjectionGeneration` | `Superseded` | `EventProjectionSupersedeNotAllowed` |
| `Failed`, `Superseded` | `ArchiveProjectionGeneration` | `Archived` | `EventProjectionArchiveNotAllowed` |

Activation of a new generation and supersession of the prior active generation MUST be one atomic operation. `ActivateProjectionGeneration` therefore coordinates the new generation transition and invokes the `SupersedeProjectionGeneration` transition for the expected prior generation in the same transaction; if either transition fails, neither is committed.

A generation MUST preserve name, generation ID, projection schema version, Event range, source checkpoint, build time, status, validation result, classification, and lag. Queries MUST expose freshness and generation. Projection data MUST NOT be presented as authoritative Aggregate state.

---

# 24. External Event Ingestion

Requirement ID: `SPEC-0470-EXT-001`.

An external adapter MUST retain a protected reference to the original delivery and then authenticate the source where required, verify integrity and replay protection, validate protocol and schema, normalize identifiers and time, map project scope, assign classification, deduplicate external and Agent09 identities, minimize provider data, and atomically create the External Event inbox record.

Provider-specific payloads and signature types MUST remain inside the adapter boundary. Authentication proves source identity, not semantic truth. Webhook, remote worker, model provider, and external Tool observations MUST be matched to the correct internal operation before use.

An External Event MUST NOT directly mutate Domain state. A validated subscriber MAY issue an authorized command with current-state, operation identity, project, classification, and policy revalidation. External replay attacks, stale callbacks, mismatched operations, and conflicting duplicate delivery IDs MUST be rejected and observable.

---

# 25. Audit and Operational Separation

Requirement ID: `SPEC-0470-AUD-001`.

Audit-critical activity MUST be recorded at the authoritative decision or action boundary, not reconstructed solely from downstream publication. Approval use, disclosure, trust or authority change, restricted access, classification lowering, deletion, privileged override, replay authorization, dead-letter discard, and projection activation where sensitive require audit.

Audit storage, access, retention, and integrity controls MUST be independently governable. Audit correction requires a linked corrective Audit Event. Ordinary Domain, Integration, or Operational Events MUST NOT replace required audit evidence.

Operational Events such as heartbeat loss, backlog, lag, endpoint health, and rebuild failure MAY have different volume and retention. They MUST NOT mutate Domain state, prove completion, prove failure from heartbeat absence, or weaken Domain and Audit retention. Alerts MAY cause an operator or authorized service to issue a command.

---

# 26. Security, Classification, and Secrets

Requirement ID: `SPEC-0470-SEC-001`.

Publisher, route, subscriber, replay, export, dead-letter, projection, and external-ingestion authorization MUST be least-privilege and deny by default. Project boundaries and classification clearance MUST be enforced before payload access and processing.

Derived Events, transformations, dead letters, archives, logs, traces, metrics, replay records, and projections MUST remain at least as restrictive as material sources unless a governed reclassification action explicitly permits lowering. Reclassification MUST be audited.

Passwords, tokens, API keys, private keys, credentials, secret environment values, unrestricted Secret Store output, and long-lived bearer links MUST NOT appear in Events. Scoped Secret References MAY appear only when the schema and policy require them; adapters resolve them at use time under authorization and MUST prevent persistence or telemetry leakage.

Errors and observability MUST expose stable identities and safe summaries, not sensitive payloads. Integrity mismatch, conflicting duplicate ID, or unauthorized injection MUST generate a protected security observation.

---

# 27. Human Authority

Requirement ID: `SPEC-0470-AUT-001`.

Human authority is final. AI and automated subscribers MAY recommend reactions but MUST NOT infer or grant approval, authorize Tool use or external disclosure, broaden project scope, lower classification, discard a dead letter, initiate unsafe replay, resolve Unknown as success or failure without evidence, or waive mandatory integrity.

Approval Events are evidence that an approval occurred, not reusable permission. Every protected reaction MUST validate approval identity, scope, target, purpose, validity window, revocation, and current policy. Human overrides remain subject to non-waivable security, ownership, integrity, and classification rules and MUST be audited.

---

# 28. Concurrency, Leases, and Restart Recovery

Requirement ID: `SPEC-0470-CON-001`.

Outbox, inbox, replay, dead-letter, and projection mutations MUST use expected versions. Claims MUST use bounded leases or equivalent ownership fencing. A stale owner MUST be unable to finalize after lease loss. Lease IDs or fencing values MUST be checked on each protected write.

Host restart MUST discover and recover pending, retry-due, and abandoned work. Recovery MUST classify external outcomes as confirmed success, confirmed failure, or Unknown; absence of local completion is not proof of external failure. Checkpoints, attempts, leases, and failure history MUST be durable.

Concurrent duplicate receipts MUST converge on one logical inbox record and one business effect. Concurrent publication workers MAY cause duplicate delivery after uncertainty but MUST preserve one Event identity. Concurrent projection activation MUST select at most one validated generation.

---

# 29. Event Application Service

Requirement ID: `SPEC-0470-APP-001`.

The Event Application Service owns orchestration for publication, receipt, validation, replay, dead letters, schema governance, and projection generations. It MAY authenticate callers, authorize operations, load records, invoke Domain commands, call Ports, persist outcomes, and emit operational or audit evidence.

It MUST NOT rewrite Event meaning, bypass ownership, call provider implementations from Domain logic, treat delivery acknowledgement as Domain completion, convert Unknown to a definitive result without evidence, or use replay to manufacture facts.

---

# 30. Common Command Contract

Requirement ID: `SPEC-0470-COMMON-001`.

Every Event subsystem command MUST include Command ID or idempotency key, actor or component, target identity, expected version when mutating an existing record, correlation, causation, project scope, classification context, requested time, and authorization context. Commands MUST return a stable result and safe normalized error.

Authorization, structural validation, idempotency lookup, expected-version validation, current-state validation, lease validation, and policy evaluation MUST precede mutation. Duplicate compatible commands return the prior result; duplicate keys with conflicting intent return `EventIdempotencyConflict`.

Command requirement IDs are stable, unique, and continuous across the Event command surface. The state tables in Sections 11, 16, 19, 22, and 23 define the only allowed lifecycle transitions and their stable invalid-state errors.

## 30.1 Outbox Commands

| Requirement ID | Command | Required behavior |
| -------------- | ------- | ----------------- |
| `SPEC-0470-CMD-001` | `RecordOutboxEvent` | Within the source transaction, validate the envelope and destination policy and create one `Pending` record; failure aborts the source mutation. |
| `SPEC-0470-CMD-002` | `PublishOutboxEvent` | Require publishable state, current publisher lease, valid destination and classification route, and expected version; create a monotonic attempt and enter `Publishing`. |
| `SPEC-0470-CMD-003` | `MarkOutboxPublished` | Require matching Event, attempt, lease or recovery authority, expected version, and acknowledgement or verified evidence; store publication evidence and enter `Published`. |
| `SPEC-0470-CMD-004` | `ScheduleOutboxRetry` | Require retryable or safely unresolved outcome, valid policy and retention; preserve Event ID, store resume evidence and due time, and enter `RetryPending`. |
| `SPEC-0470-CMD-005` | `MarkOutboxFailed` | Require a known terminal publication failure; preserve attempt evidence and enter `Failed`. Unknown MUST NOT use this command. |
| `SPEC-0470-CMD-006` | `DeadLetterOutboxEvent` | Require a terminal or exhausted known failure, or an unresolved publication outcome that an authorized retention-bounded policy can no longer reconcile or safely retry. Preserve `Unknown` as uncertainty rather than reclassifying it as failure; atomically enter `DeadLettered` and create one linked `Open` dead-letter record. |
| `SPEC-0470-CMD-007` | `ArchiveOutboxEvent` | Require retention eligibility and no blocking hold; enter `Archived` while preserving Event identity and publication history. |

## 30.2 Inbox Commands

| Requirement ID | Command | Required behavior |
| -------------- | ------- | ----------------- |
| `SPEC-0470-CMD-008` | `ReceiveIntegrationEvent` | Validate receipt boundary inputs and create `Received`, or return the compatible existing record, for Subscriber, Event, and processing context. |
| `SPEC-0470-CMD-009` | `ValidateInboxEvent` | Require validation ownership and move `Received`, or a validation-phase retry, to `Validating`; evaluate identity, type, schema, payload, source, project, classification, subscription, replay, integrity, and duplicate status. |
| `SPEC-0470-CMD-010` | `MarkInboxValidated` | Require a successful recorded validation result and enter `Validated`; validation success MUST NOT begin subscriber side effects. |
| `SPEC-0470-CMD-011` | `ProcessInboxEvent` | Require `Validated`, or a processing-phase retry, and processing ownership; enter `Processing` before invoking registered idempotent subscriber behavior. |
| `SPEC-0470-CMD-012` | `MarkInboxProcessed` | Require durable subscriber effect or compatible prior result, matching attempt, lease, and expected version; store result and enter `Processed`. |
| `SPEC-0470-CMD-013` | `ScheduleInboxRetry` | Require retryable validation or processing failure and policy allowance; preserve Event, attempt history, resume phase, and due time and enter `RetryPending`. |
| `SPEC-0470-CMD-014` | `RejectInboxEvent` | Require a non-retryable validation or authorization result; preserve safe rationale and enter `Rejected`. |
| `SPEC-0470-CMD-015` | `MarkInboxFailed` | Require a known non-retryable or exhausted validation or processing failure; preserve evidence and enter `Failed`. |
| `SPEC-0470-CMD-016` | `DeadLetterInboxEvent` | Require `Failed`; atomically enter `DeadLettered` and create one linked `Open` dead-letter record preserving the original Event. |
| `SPEC-0470-CMD-017` | `ArchiveInboxEvent` | Require an eligible terminal state and retention policy; enter `Archived` while preserving deduplication and processing history as required. |

## 30.3 Replay Commands

| Requirement ID | Command | Required behavior |
| -------------- | ------- | ----------------- |
| `SPEC-0470-CMD-018` | `CreateReplay` | Validate purpose, range, filters, project, target, mode, actor, approval, classification, and side-effect policy; create `Created`. |
| `SPEC-0470-CMD-019` | `StartReplay` | Require `Created`, target compatibility, ownership lease, and expected version; enter `Running` from the initial durable position. |
| `SPEC-0470-CMD-020` | `PauseReplay` | Stop acquisition of new work, settle or fence in-flight work, preserve checkpoint, and enter `Paused` without changing Events. |
| `SPEC-0470-CMD-021` | `ResumeReplay` | Require `Paused`; revalidate authority, target, schemas, and checkpoint, reacquire ownership, and enter `Running`. |
| `SPEC-0470-CMD-022` | `CompleteReplay` | Require `Running`, range exhaustion, durable processing results, no unresolved required gap, and validation success; enter `Completed`. |
| `SPEC-0470-CMD-023` | `FailReplay` | Preserve checkpoint, failure history, and processed range and enter `Failed`; do not roll back successful work in an inactive projection generation. |
| `SPEC-0470-CMD-024` | `ArchiveReplay` | Require `Completed` or `Failed`, retention eligibility, and no blocking investigation; enter `Archived`. |

## 30.4 Dead-Letter Commands

| Requirement ID | Command | Required behavior |
| -------------- | ------- | ----------------- |
| `SPEC-0470-CMD-025` | `StartDeadLetterInvestigation` | Require `Open`, investigation authority, and expected version; record owner and enter `Investigating`. |
| `SPEC-0470-CMD-026` | `MarkDeadLetterCorrected` | Require `Investigating` and correction evidence such as an approved transformer or subscriber fix; enter `Corrected` without editing the original Event. |
| `SPEC-0470-CMD-027` | `ReplayDeadLetter` | Require `Corrected`, supported schema or approved transformer, authorization, explicit replay mode, and idempotent target; enter `Replaying` and create a separate replay processing record. |
| `SPEC-0470-CMD-028` | `ResolveDeadLetter` | Require investigation or replay evidence, resolution classification, actor, rationale, and expected version; enter `Resolved` and never edit the original Event. |
| `SPEC-0470-CMD-029` | `MarkDeadLetterReplayFailed` | Require `Replaying`; preserve replay failure and return to `Corrected` for further remediation or another authorized replay. |
| `SPEC-0470-CMD-030` | `DiscardDeadLetter` | Require an allowed non-replaying state, Human or delegated administrative authority, rationale, retention and hold validation, and audit; enter `Discarded`. |
| `SPEC-0470-CMD-031` | `ArchiveDeadLetter` | Require `Resolved` or `Discarded`, retention eligibility, and no hold; enter `Archived` while preserving governed lineage. |

## 30.5 Projection Commands

| Requirement ID | Command | Required behavior |
| -------------- | ------- | ----------------- |
| `SPEC-0470-CMD-032` | `CreateProjectionGeneration` | Validate projection schema, source range, authorization, and capacity policy; create an isolated `Creating` generation. |
| `SPEC-0470-CMD-033` | `StartProjectionReplay` | Require `Creating`, source compatibility, worker lease, and expected version; enter `Replaying` and persist the initial checkpoint. |
| `SPEC-0470-CMD-034` | `StartProjectionValidation` | Require replay range exhaustion and durable checkpoint; enter `Validating` and evaluate continuity and projection invariants. |
| `SPEC-0470-CMD-035` | `MarkProjectionReady` | Require `Validating` and successful validation evidence; enter `Ready`. |
| `SPEC-0470-CMD-036` | `FailProjectionGeneration` | Require an eligible non-active build state and known failure; preserve checkpoint and validation evidence and enter `Failed`. |
| `SPEC-0470-CMD-037` | `ActivateProjectionGeneration` | Require `Ready`, successful validation, current source compatibility, expected active generation, and authority; atomically enter `Active` with prior-generation supersession. |
| `SPEC-0470-CMD-038` | `SupersedeProjectionGeneration` | Require the expected prior `Active` generation and a replacement being activated in the same transaction; enter `Superseded`. |
| `SPEC-0470-CMD-039` | `ArchiveProjectionGeneration` | Require `Failed` or `Superseded` and retention eligibility; enter `Archived` and preserve lineage and validation metadata. |

---

# 31. Query Contracts

Requirement ID: `SPEC-0470-QRY-001`.

Queries MUST NOT mutate state. Every query MUST authorize project and classification before returning data, redact protected fields, use bounded pagination for collections, provide stable ordering, and identify consistency and freshness. Operational projections MUST NOT be presented as authoritative Event history.

| Query | Required result contract |
| ----- | ------------------------ |
| `GetEvent` | Canonical immutable envelope, derivation, integrity status, and authorized delivery summary by Event ID. |
| `GetEventsByAggregate` | Events for Aggregate type and ID ordered by source version, with gaps and conflicts visible. |
| `GetEventsByCorrelation` | Authorized Events grouped by correlation with causal links; timestamp ordering labeled non-global. |
| `GetEventsByCausation` | Directly caused Events and resolvable immediate cause references. |
| `GetEventsByTask` | Task-scoped authorized Event timeline across related sources. |
| `GetEventsByWorkflow` | Workflow and Step Event timeline preserving each source stream. |
| `GetEventsByExecution` | Execution and Attempt timeline preserving source versions and Unknown observations. |
| `GetEventsByTool` | Tool Registration and Invocation timeline with provider details minimized. |
| `GetEventsByReasoningOperation` | Reasoning, model invocation, and escalation-linked timeline with disclosure controls. |
| `GetEventsByKnowledgeEntry` | Knowledge Entry and Version timeline with authority and classification changes. |
| `GetOutboxBacklog` | Counts and bounded records by state, age, destination policy, category, and project, with freshness. |
| `GetFailedOutboxRecords` | Failed and dead-lettered publication records with safe attempt summaries. |
| `GetSubscriberInbox` | Subscriber processing records by state, type, project, and time, with duplicate and replay markers. |
| `GetSubscriberLag` | Source position, processed position, event/time lag, gaps, and measurement time; best-effort operational consistency. |
| `GetDeadLetters` | Authorized dead-letter summaries, failure categories, resolution state, age, and replay references. |
| `GetReplay` | Replay definition, authority, mode, target, range, state, checkpoint, and safe outcome. |
| `GetReplayProgress` | Durable processed, skipped, failed, remaining, gap, and checkpoint observations with freshness. |
| `GetProjectionGeneration` | Generation identity, schema, range, state, checkpoint, validation, lag, and active status. |
| `GetEventSchema` | Cataloged schema version, semantics, fields, compatibility, classification, deprecation, and transformers. |
| `GetEventCatalogEntry` | Event owner, category, versions, consumers, retention, documentation, and compatibility status. |

Event history queries SHOULD be `HistoricalSnapshot` or `TransactionallyCurrent` according to storage. Backlog, lag, and health queries are `BestEffortOperational`. Projection queries are `ProjectionWithLag` and MUST expose generation and source checkpoint.

---

# 32. Read Models

Requirement ID: `SPEC-0470-RDM-001`.

The implementation MUST support the following logical read models where their corresponding queries are exposed:

| Read model | Minimum content |
| ---------- | --------------- |
| Event Timeline | occurred time, type, owner, source version, actor, correlation, causation, summary, classification, and processing status; no implied global order. |
| Correlation Timeline | commands, Domain and Integration Events, subscriber processing, resulting commands, Audit references, and Operational observations. |
| Aggregate History | one Aggregate's contiguous version sequence, gaps, corrections, and Event references. |
| Task Activity Timeline | Task-family facts and classified links to Workflow, Execution, approval, and completion evidence. |
| Workflow Activity Timeline | Workflow and Step facts with separate source identities and causal links. |
| Execution Attempt Timeline | Execution and Attempt facts, Invocation links, late results, timeout, recovery, and Unknown state. |
| Tool Activity Timeline | registration, capability, health, trust, worker, and Invocation facts. |
| Reasoning Timeline | Reasoning Operation, model invocation, validation, retry, and escalation facts. |
| Knowledge Change Timeline | candidate, Entry, Version, authority, classification, conflict, publication, invalidation, and archival facts. |
| Outbox Health | backlog by state and age, attempt and failure summaries, lease state, and publication latency. |
| Subscriber Health | inbox state, lag, duplicates, retries, gaps, unsupported versions, and processing latency. |
| Dead-Letter Summary | open count, age, category, classification, failure, owner, resolution, and replay status. |
| Replay Progress | mode, target, range, checkpoint, processed, failed, remaining, gaps, state, and freshness. |
| Projection Freshness | active generation, schema, source checkpoint, lag, validation, and rebuild status. |

All read models are derived, classification-filtered, versioned, rebuildable, and non-authoritative. They MUST retain source positions and freshness metadata.

---

# 33. Port Contracts

`docs/03-Domain/0370-EventModel.md` does not declare a logical Port list. The Ports in this section are downstream implementation contracts derived from the behaviors and architecture boundaries in `0370`; they MUST NOT be represented as upstream Domain Ports.

## 33.1 Event Repository Port

Requirement ID: `SPEC-0470-PRT-001`.

The Event Repository Port MUST append immutable Events with Event ID uniqueness and expected stream version, read by Event ID, Aggregate, type, correlation, causation, project, time, and source position, verify integrity, expose gaps, and support authorized bounded replay ranges. Conflicting duplicate IDs, corrupted data, unsupported stored versions, and unavailable storage MUST be explicit.

## 33.2 Outbox Repository Port

Requirement ID: `SPEC-0470-PRT-002`.

The Outbox Repository Port MUST create a record in the source transaction, load by ID, claim due records with fencing, renew and release leases, transition with expected version, preserve attempts, and query backlog and abandoned work. It MUST participate in the source state transaction or provide a proven equivalent atomicity boundary.

## 33.3 Publication Port

Requirement ID: `SPEC-0470-PRT-003`.

The Publication Port MUST accept a canonical Event, destination policy, classification context, and stable publication identity and return Acknowledged, Rejected, RetryableFailure, PermanentFailure, or Unknown with safe evidence. It SHOULD support status lookup by publication identity. It MUST NOT expose transport or serialization types to the Application or Domain layers.

## 33.4 Inbox Repository Port

Requirement ID: `SPEC-0470-PRT-004`.

The Inbox Repository Port MUST atomically create-or-load by Subscriber, Event, and context, claim and fence processing, transition with expected version, preserve attempts and prior results, discover abandoned and due work, and retain deduplication state for the governed redelivery window.

## 33.5 Subscription Repository Port

Requirement ID: `SPEC-0470-PRT-005`.

The Subscription Repository Port MUST provide authorized subscription definitions, accepted types and versions, scope, clearance, state, retry and dead-letter policy, starting position, and governed change history.

## 33.6 Schema Catalog Port

Requirement ID: `SPEC-0470-PRT-006`.

The Schema Catalog Port MUST register and retrieve immutable schema versions, owners, compatibility decisions, consumer support, deprecation, and transformer chains. Registration MUST reject semantic reuse and unverified incompatible changes.

## 33.7 Schema Validation and Transformer Ports

Requirement ID: `SPEC-0470-PRT-007`.

The Schema Validation Port MUST validate envelope and payload against an exact catalog version and return field-safe violations. The Transformer Port MUST perform only approved deterministic transformations, return provenance and classification effects, and fail unsupported conversion explicitly.

## 33.8 Dead-Letter Repository Port

Requirement ID: `SPEC-0470-PRT-008`.

The Dead-Letter Repository Port MUST preserve original Events and complete failure history, enforce expected version and restricted access, query resolution work, and retain replay, discard, audit, and archival lineage.

## 33.9 Replay Repository and Source Ports

Requirement ID: `SPEC-0470-PRT-009`.

The Replay Repository Port MUST persist contexts, leases, state, checkpoints, attempts, and outcomes. The Replay Source Port MUST provide authorized, bounded, stable historical ranges with source positions, integrity status, and ordering metadata without modifying originals.

## 33.10 Projection Repository Port

Requirement ID: `SPEC-0470-PRT-010`.

The Projection Repository Port MUST isolate generations, apply idempotently with expected source position, record gaps and checkpoints, validate generations, atomically activate one ready generation, and preserve active state on failed rebuild.

## 33.11 External Ingestion Ports

Requirement ID: `SPEC-0470-PRT-011`.

Provider-specific adapters MUST expose normalized Ports for source authentication, integrity verification, replay protection, external identity deduplication, and protected original-payload references. Normalized outcomes MUST distinguish Invalid, Unauthorized, Duplicate, Conflict, Accepted, and Unknown.

## 33.12 Supporting Ports

Requirement ID: `SPEC-0470-PRT-012`.

Application services MAY depend on provider-neutral Ports for authorization, approval validation, classification policy, audit recording, abstract time, identity, retention and legal hold, archive, integrity verification, observability, and scheduler wake-up. Failure of observability MUST NOT change Event truth.

---

# 34. Event-Family Traceability

Requirement ID: `SPEC-0470-TRC-001`.

| Family from `0370` | Owning specification | Contract |
| ------------------ | -------------------- | -------- |
| Task Event family | `docs/04-Specification/0410-TaskSpecification.md` | Task Aggregate owns Task facts; Event subsystem owns envelope, publication, delivery, replay, and schema behavior. |
| Workflow Event family | `docs/04-Specification/0420-WorkflowSpecification.md` | Workflow and Workflow Step facts preserve their owning source identity and version. |
| Execution Event family | `docs/04-Specification/0430-ExecutionSpecification.md` | Execution and Attempt facts preserve uncertainty and MUST NOT authorize blind retry or result acceptance. |
| Tool Event family | `docs/04-Specification/0440-ToolSpecification.md` | Tool Registration and Tool Invocation facts preserve trust, capability, worker, health, and external-operation boundaries. |
| Agent and Escalation Event families | `docs/04-Specification/0450-AgentSpecification.md` | Reasoning, model invocation, escalation, approval, and disclosure facts preserve Local First and Human authority. |
| Knowledge Event family | `docs/04-Specification/0460-KnowledgeSpecification.md` | Memory, Candidate, Entry, Version, authority, conflict, and usage facts preserve provenance and classification. |

Each owning Specification defines when its facts occur and their Domain payload; this Specification defines their common lifecycle. Because all affected documents are Draft, semantic-name differences are compatibility gaps rather than approved aliases or an automatic implementation stop. This Draft MAY catalog an owning Specification name when its catalog entry records that Specification as provenance and links the corresponding `0370` gap. It MUST NOT silently alias, rewrite, or claim wire compatibility between different names.

## 34.1 Draft Compatibility Gaps

The Workflow families in Section 139 of `0370-EventModel.md` and Section 78 of `0420-WorkflowSpecification.md` have been compared as complete sets. Their exact-name intersection is:

* `WorkflowCreated`, `WorkflowValidated`, `WorkflowValidationFailed`, `WorkflowMarkedReady`, `WorkflowStarted`
* `WorkflowBlocked`, `WorkflowUnblocked`, `WorkflowSuspended`, `WorkflowResumed`
* `WorkflowReplanningStarted`, `WorkflowCancellationRequested`, `WorkflowCancelled`, `WorkflowFailed`, `WorkflowCompleted`, `WorkflowArchived`
* `WorkflowStepReady`, `WorkflowStepAwaitingApproval`, `WorkflowStepAwaitingInput`, `WorkflowStepQueued`
* `WorkflowStepRetryScheduled`, `WorkflowStepRecoveryStarted`, `WorkflowStepBlocked`, `WorkflowStepSkipped`, `WorkflowStepFailed`, `WorkflowStepCancelled`

Exact spelling alone does not waive payload, occurrence-point, source-owner, or version review. Every non-intersection member or potential semantic replacement is inventoried below.

| `0370-EventModel.md` baseline | `0420-WorkflowSpecification.md` owning Draft | Classification | Gap and required disposition |
| ----------------------------- | --------------------------------------------- | -------------- | ---------------------------- |
| `WorkflowValidationStarted` | none | Missing | `0420` has validation outcomes but no validation-start fact. Do not infer it from `WorkflowValidated` or `WorkflowValidationFailed`. |
| `WorkflowAwaitingApproval` | `WorkflowApprovalObserved` | Semantic substitution | Awaiting approval and observing approval are different facts at different points. Keep separate identities; neither silently replaces the other. |
| `WorkflowAwaitingInput` | `WorkflowInputRecorded` | Semantic substitution | Awaiting input and recording input are opposite lifecycle observations. Do not treat the owning Event as an alias for the baseline state fact. |
| `WorkflowSuspensionRequested` | none | Missing | `0420` begins at `WorkflowSuspended`; request intent and completed suspension MUST NOT be collapsed. |
| `WorkflowRecoveryStarted` | none | Missing | `WorkflowStepRecoveryStarted` exists in both families but is Step-scoped and is not an Aggregate-level replacement. |
| `WorkflowRecoveryCompleted` | none | Missing | `WorkflowStepRecoveryCompleted` is Step-scoped and MUST NOT be substituted for Aggregate recovery completion. |
| `WorkflowSuperseded` | `WorkflowRevisionApplied`, `WorkflowReplanned` | Semantic substitution | Revision and replanning may preserve the Workflow identity, while supersession may terminate it. Resolve lifecycle, source version, and terminality before choosing a contract. |
| `WorkflowStepCreated` | `WorkflowStepAdded` | Renamed | These may describe the same insertion fact, but owner vocabulary and exact occurrence require an explicit rename decision and migration treatment. |
| `WorkflowStepEvaluated` | none | Missing | Readiness or scheduling outcomes MUST NOT be used to synthesize an evaluation fact. |
| `WorkflowStepDispatching` | `WorkflowStepDispatchStarted` | Renamed | Similar transition vocabulary does not prove identical occurrence or payload. Keep separate catalog identities until the rename is approved. |
| `WorkflowStepExecutionAttached` | `ExecutionAttachedToWorkflowStep` | Renamed | Subject and ownership emphasis differ. Resolve source Aggregate, occurrence point, and payload before treating this as a rename. |
| `WorkflowStepAwaitingVerification` | `WorkflowStepVerificationStarted` | Semantic substitution | Awaiting verification and verification work starting are distinct facts and may not occur at the same source version. |
| `WorkflowStepSucceeded` | `WorkflowStepExecutionSucceeded`, `WorkflowStepVerified`, `WorkflowStepCompleted` | Split | `0420` separates execution success, verification, and completion. Do not collapse the owning family or expand the baseline fact implicitly. |
| `WorkflowStepSuperseded` | none | Missing | Step removal, revision, failure, or Workflow replanning MUST NOT be interpreted as Step supersession without an explicit contract. |
| none | `WorkflowStepUpdated` | Missing | Additional owning Draft fact absent from the Domain baseline; catalog only with `0420` provenance. |
| none | `WorkflowStepRemoved` | Missing | Additional owning Draft fact; it MUST NOT silently substitute for `WorkflowStepSuperseded`. |
| none | `WorkflowDependencyAdded` | Missing | Additional owning Draft fact absent from the Domain baseline. |
| none | `WorkflowDependencyRemoved` | Missing | Additional owning Draft fact absent from the Domain baseline. |
| none | `WorkflowStepExecutionStarted` | Missing | Additional execution-lifecycle fact; it is not equivalent to dispatch start or attachment. |
| none | `WorkflowStepProgressRecorded` | Missing | Additional observational fact absent from the Domain baseline. |
| none | `WorkflowStepResultRejected` | Missing | Additional verification-result fact absent from the Domain baseline. |
| none | `WorkflowStepExecutionFailed` | Missing | Additional execution-specific failure fact; `WorkflowStepFailed` exists in both sets and remains a distinct broader fact. |
| none | `WorkflowStepRetryPending` | Missing | Additional retry-state fact; it is not an alias for `WorkflowStepRetryScheduled`. |
| none | `WorkflowStepRecoveryCompleted` | Missing | Additional Step recovery-completion fact; it is not `WorkflowRecoveryCompleted`. |
| none | `WorkflowStepUnblocked` | Missing | Additional Step-scoped fact; Aggregate `WorkflowUnblocked` remains distinct. |
| none | `WorkflowStepCancellationRequested` | Missing | Additional request fact; it is not equivalent to completed `WorkflowStepCancelled`. |
| none | `WorkflowRestored` | Missing | Additional owning Draft lifecycle fact absent from the Domain baseline. |

## 34.2 Other Draft Gaps

| `0370-EventModel.md` baseline | Owning Specification Draft | Classification | Gap and required disposition |
| ----------------------------- | -------------------------- | -------------- | ---------------------------- |
| none | `TaskReadinessValidationFailed` in `0410-TaskSpecification.md` | Missing | Additional Task Draft fact. It MAY be cataloged with `0410` provenance while its addition to the Domain baseline is unresolved. |
| none | `AcceptanceCriterionRemoved` in `0410-TaskSpecification.md` | Missing | Additional Task Draft fact. It MUST retain a distinct identity and explicit source version. |
| none | `TaskApprovalObserved` in `0410-TaskSpecification.md` | Missing | Additional Task Draft observation. It MUST NOT be interpreted as approval authority. |

These gaps MUST be resolved in the authoritative Domain and owning Specification documents before this Specification becomes `Approved` or any affected Event is exposed through a public API or separately versioned external contract. Resolution MUST state whether an Event is retained, renamed as a breaking change, replaced, split, or added; identify migration and consumers; and update catalog provenance. Draft implementation and internal catalog work MAY proceed using the owning Specification names only when the gap is visible and no silent alias or external compatibility claim is made.

---

# 35. Retention, Archive, Redaction, and Deletion

Requirement ID: `SPEC-0470-RET-001`.

Retention MUST be category-, classification-, project-, legal-hold-, and deduplication-aware. Inbox deduplication MUST outlive expected redelivery. Audit retention MAY exceed Domain and Integration retention; Operational retention MAY be shorter.

Archive MUST preserve identity, type, schema, source, time, correlation, causation, classification, provenance, integrity, and authorized retrieval. Hard deletion is exceptional and MUST coordinate source history, outbox, inbox, dead letters, replay archives, projections, indexes, backups, and external retention.

Improper sensitive content requires governed redaction that identifies affected fields, removes derived copies where required, preserves identity and audit metadata, records the action, and triggers security review. Historical meaning MUST NOT be silently altered.

---

# 36. Observability

Requirement ID: `SPEC-0470-OBS-001`.

Implementations SHOULD expose outbox backlog and age, publication latency and failures, Unknown outcomes, subscriber lag and processing latency, duplicate rate, retries, dead letters, unsupported schemas, gaps, replay progress, projection lag, lease loss, and integrity incidents.

Logs MAY include Event ID, type, source identity, correlation, causation, attempt, subscriber result, and safe failure category. Metrics MUST control cardinality and classification. Full payloads and secrets MUST NOT be logged. Operational health does not alter Domain Event truth.

---

# 37. Error Model

Requirement ID: `SPEC-0470-ERR-001`.

Baseline errors are:

* `EventNotFound`
* `EventAlreadyExists`
* `EventVersionConflict`
* `EventOutboxAlreadyExists`
* `EventOutboxNotPublishable`
* `EventOutboxInvalidState`
* `EventOutboxRetryNotAllowed`
* `EventOutboxDeadLetterNotAllowed`
* `EventOutboxArchiveNotAllowed`
* `EventInboxDuplicateConflict`
* `EventInboxValidationNotAllowed`
* `EventInboxProcessingNotAllowed`
* `EventInboxInvalidState`
* `EventInboxRetryNotAllowed`
* `EventInboxRejectNotAllowed`
* `EventInboxDeadLetterNotAllowed`
* `EventInboxArchiveNotAllowed`
* `EventReplayAlreadyExists`
* `EventReplayStartNotAllowed`
* `EventReplayPauseNotAllowed`
* `EventReplayResumeNotAllowed`
* `EventReplayCompletionNotAllowed`
* `EventReplayFailNotAllowed`
* `EventReplayArchiveNotAllowed`
* `EventDeadLetterInvestigationNotAllowed`
* `EventDeadLetterCorrectionNotAllowed`
* `EventDeadLetterReplayNotAllowed`
* `EventDeadLetterResolutionNotAllowed`
* `EventDeadLetterInvalidState`
* `EventDeadLetterDiscardNotAllowed`
* `EventDeadLetterArchiveNotAllowed`
* `EventProjectionAlreadyExists`
* `EventProjectionReplayNotAllowed`
* `EventProjectionValidationNotAllowed`
* `EventProjectionReadyNotAllowed`
* `EventProjectionFailNotAllowed`
* `EventProjectionActivationNotAllowed`
* `EventProjectionSupersedeNotAllowed`
* `EventProjectionArchiveNotAllowed`
* `EventInvalidEnvelope`
* `EventPayloadInvalid`
* `EventSchemaNotFound`
* `EventSchemaUnsupported`
* `EventSchemaIncompatible`
* `EventTransformationUnsupported`
* `EventDuplicateConflict`
* `EventOrderingGap`
* `EventIntegrityViolation`
* `EventAuthorizationDenied`
* `EventClassificationViolation`
* `EventProjectScopeViolation`
* `EventSecretDetected`
* `EventRouteUnavailable`
* `EventPublicationFailed`
* `EventPublicationOutcomeUnknown`
* `EventPublisherLeaseConflict`
* `EventSubscriberNotFound`
* `EventSubscriptionDisabled`
* `EventSubscriberFailed`
* `EventInboxLeaseConflict`
* `EventRetryNotAllowed`
* `EventRetryExhausted`
* `EventDeadLettered`
* `EventDeadLetterResolutionRequired`
* `EventReplayNotAuthorized`
* `EventReplayConflict`
* `EventReplayFailed`
* `EventProjectionGap`
* `EventProjectionValidationFailed`
* `EventProjectionActivationConflict`
* `EventExternalSourceInvalid`
* `EventExternalReplayDetected`
* `EventPersistenceUnavailable`
* `EventTransactionFailed`
* `EventIdempotencyConflict`
* `EventInternalFailure`

Errors MUST expose stable code, category, retryability, safe message, target identity, expected and actual version where safe, correlation, classification, and protected detail reference. Adapter and provider failures MUST be normalized. Unknown outcome MUST remain distinct from failure. Errors MUST NOT leak payloads, credentials, routes, or security-sensitive validation detail.

---

# 38. Acceptance Criteria

The implementation MUST satisfy:

1. Events are immutable past facts and never commands or permissions.
2. The canonical envelope is complete, schema-valid, classified, correlated, and secret-free.
3. Accepted Domain mutation, version increment, Event, and required outbox are atomic.
4. Failed source persistence creates neither partial state nor orphan outbox work.
5. Publication failure never rolls back committed Domain state.
6. Publisher retry and restart preserve Event identity.
7. Unknown publication outcome is reconciled or safely redelivered, never guessed.
8. Lease loss fences stale publishers, subscribers, replay workers, and projection workers.
9. At-least-once delivery does not duplicate business effects.
10. Inbox receipt and processing state are durable and restart-safe.
11. Subscribers revalidate current state and authority before commands.
12. No Event grants approval, Tool permission, retry permission, disclosure authority, or Human authority.
13. Aggregate source ordering is preserved or gaps are explicitly handled without invented state.
14. Conflicting duplicate identity is treated as an integrity defect.
15. Unsupported schema or enum semantics are not guessed.
16. Cataloged versions, consumers, compatibility, and deprecation are traceable.
17. Transformers preserve provenance, meaning, and classification.
18. Dead letters preserve the original Event and complete failure history.
19. Replay is authorized, explicit, idempotent, and creates no new Domain facts.
20. Projection rebuild isolates generations and cannot corrupt the active generation.
21. External Events remain untrusted and cannot mutate Domain state directly.
22. Audit-critical evidence is recorded at the authoritative boundary and remains separate from telemetry.
23. Classification propagates through outbox, inbox, dead letter, replay, archive, and projection.
24. Secret-bearing Events are rejected before publication or processing.
25. Every query and read model enforces authorization, classification, pagination, and freshness semantics.
26. The command surface from `0370-EventModel.md` Sections 151-161, query surface from Section 162, and read models from Section 163 are implemented or explicitly capability-gated; additional commands in Section 30 of this Specification complete the declared state machines.
27. Event families remain traceable to `0410`-`0460`, and Draft naming gaps remain explicit, provenance-bearing, and free of silent aliases pending resolution before approval or public API exposure.
28. Transport, serialization, storage, and vendor choices remain behind Ports.
29. Human authority is preserved and protected reactions revalidate approval scope.
30. Historical Events remain readable through supported migration and replay paths.

---

# 39. Core Acceptance Scenarios

## 39.1 Atomic Source Mutation

Given an authorized command accepted by an Aggregate
When state persistence succeeds
Then the resulting version, Domain Event, and required outbox record commit in one transaction.

Given outbox creation fails
When the same transaction is committed
Then the Aggregate mutation MUST fail and no success Event is visible.

## 39.2 Lost Publication Acknowledgement

Given publication may have succeeded but acknowledgement was lost
When the publisher restarts or its lease expires
Then the attempt remains Unknown
And status is reconciled where possible or the same Event ID is safely republished
And no new Domain fact is created.

## 39.3 Duplicate Subscriber Delivery

Given an Event has already produced a durable business effect
When the same Event ID is delivered again to the same subscriber
Then the prior compatible result is returned
And no duplicate command, dispatch, approval use, or projection increment occurs.

## 39.4 Ordering Gap

Given a strict projection expects source version 19
When version 20 arrives
Then the source projection pauses and records the gap
And it retrieves missing history, queries authoritative state, or rebuilds
And it does not invent version 19.

## 39.5 Unsupported Version

Given a subscriber does not support an Event schema version
When no approved transformer exists
Then processing is rejected or dead-lettered according to policy
And the original Event is preserved
And field semantics are not guessed.

## 39.6 Projection Rebuild

Given an active projection generation
When a new generation rebuild fails validation
Then the old generation remains active.

Given rebuild validation succeeds
When activation wins expected-generation concurrency
Then exactly one new generation becomes active and no Domain Event is created by replay.

## 39.7 External Callback

Given an authenticated external callback with a valid delivery identity
When schema, replay, operation, project, and classification checks pass
Then one normalized External Event inbox record is created
And any Domain change occurs only through a separately authorized idempotent command.

## 39.8 Approval Event Reaction

Given an `EscalationApproved` Event
When a disclosure subscriber reacts
Then it reloads approval scope, validity, target, purpose, and current policy
And disclosure proceeds only through an authorized command
And the Event itself is not treated as permission.

## 39.9 Dead-Letter Replay

Given a poison Event was corrected through an approved transformer or subscriber fix
When an authorized operator invokes `ReplayDeadLetter`
Then a separate replay record processes the immutable original
And the dead-letter history remains preserved
And duplicate business effects remain impossible.

---

# 40. Comprehensive Test Requirements

## 40.1 Domain and Contract Tests

Tests MUST verify envelope required fields; stable identity; past-tense semantic naming; source version alignment; correlation and causation; immutable payload; secret and oversized-content rejection; valid category rules; no external I/O during Domain Event creation; invalid mutation emits no success Event; and every baseline Event family is cataloged.

## 40.2 Atomicity and Persistence Tests

Tests MUST verify state/outbox commit and rollback, Event ID uniqueness, expected stream version, every allowed and rejected Outbox, Inbox, Replay, Dead-Letter, and Projection transition, stable transition error mapping, monotonic attempts, concurrent create-or-load deduplication, lease fencing, dead-letter lineage, replay checkpoint durability, projection generation isolation, archive integrity, and corruption detection. A contract test MUST assert that the complete command requirement range in Section 30 is unique, continuous, and identifies exactly one command per requirement.

Use failure injection before state write, between state and outbox writes, before commit, after commit, before publication, after publication but before acknowledgement, before inbox effect, after effect but before completion, and during checkpoint and activation writes.

## 40.3 Publisher Tests

Tests MUST cover pending publication, transient retry, terminal failure, route denial, classification violation, payload rejection, lost acknowledgement, status reconciliation, duplicate publication, publisher crash, restart recovery, lease renewal conflict, lease expiry, stale-owner finalization denial, retry retention expiry, and dead-letter transition.

## 40.4 Subscriber and Idempotency Tests

Tests MUST cover valid receipt, duplicate receipt races, conflicting duplicate ID, unsupported type and version, disabled subscription, project denial, classification denial, malformed payload, transient processing retry, poison isolation, crash before effect, crash after effect, duplicate command prevention, source-state revalidation, stale Event handling, and exactly-once accepted business effect.

## 40.5 Ordering Tests

Tests MUST cover contiguous source versions, gap detection, missing Event recovery, out-of-order delivery, late terminal Events, duplicate source version conflict, commutative consumer policy, strict consumer pause, no global-order assumption, and timestamp skew.

## 40.6 Schema and Compatibility Tests

Tests MUST cover old-version reading, additive optional fields, explicit defaults, safe unknown fields, unknown enum rejection or preservation, breaking removal and rename rejection, changed units and meaning rejection, transformer determinism, provenance, chained transformations, classification preservation, unsafe downgrade rejection, catalog deprecation, and consumer support reporting.

## 40.7 Replay and Projection Tests

Tests MUST cover every replay mode, unauthorized replay, classification filtering, original ID and time preservation, side effects disabled by default, idempotent authorized recovery, pause/resume/restart, checkpoint recovery, source gap, corrupt Event, failed rebuild isolation, validation failure, activation race, freshness reporting, and proof that replay creates no new Domain facts.

## 40.8 External Ingestion Tests

Tests MUST cover source authentication, invalid integrity evidence, replay attack, duplicate delivery, conflicting delivery ID, clock skew, invalid protocol and schema, operation mismatch, project mismatch, classification assignment, stale callback, provider payload containment, and command authorization after normalization.

## 40.9 Security and Audit Tests

Tests MUST cover unauthorized publisher and subscriber, cross-project access, Restricted routing, secret detection, dead-letter access, replay and export authority, classification lowering, audit correction, audit tamper detection, Human approval scope and revocation, AI authority denial, safe error redaction, and telemetry payload exclusion.

## 40.10 Query and Read-Model Tests

Tests MUST cover authorization per item, stable pagination, deterministic ordering, source gaps, correlation and causation links, freshness and lag, generation identity, redaction, archive lookup, not-found behavior, projection non-authority labels, and no mutation from queries.

## 40.11 Architecture and Adapter Tests

Tests MUST verify no Infrastructure SDK, transport message, serializer, or vendor type appears in Domain Events, Application commands, queries, or Ports; subscribers never directly mutate source Aggregates; audit remains distinct; provider payloads remain in adapters; and transport replacement does not change canonical Event semantics.

## 40.12 Performance and Resilience Tests

Tests SHOULD measure publication and subscriber throughput, backlog recovery, duplicate storms, hot source streams, replay throughput, projection lag, dead-letter growth, catalog availability loss, storage outage, graceful shutdown, and restart. Optimization MUST NOT weaken atomicity, idempotency, authorization, ordering, or classification.

---

# 41. Compatibility Requirements

Requirement ID: `SPEC-0470-CMP-001`.

Event Type meaning, Event ID, source identity and version, occurred time, correlation, causation, classification, payload semantics, provenance, outbox and inbox identities, dead-letter history, and replay history MUST remain stable across compatible change.

Producers MUST publish only cataloged versions. Consumers MUST declare supported versions and safely reject unsupported semantics. A breaking change requires a new major schema version, migration and replay tests, consumer impact analysis, deprecation window, and rollback plan. Historical Events MUST remain readable directly or through approved transformers.

An Event type MUST NOT be repurposed. New optional fields MUST define absence semantics. Unknown fields MUST be preserved or ignored safely according to the contract. Unknown enum values MUST never map to a privileged, successful, approved, or less restrictive default.

---

# 42. Migration Requirements

Requirement ID: `SPEC-0470-MIG-001`.

Schema migration MUST inventory producers, consumers, archives, dead letters, replay targets, projections, and Audit dependencies; register new schemas and transformers; run compatibility and historical replay tests; deploy tolerant consumers before producers where applicable; monitor mixed versions; and retain rollback capability.

Transport migration MUST preserve canonical contracts, Event IDs, source order metadata, outbox states, publication identities, subscriber positions, inbox deduplication, classification routes, dead letters, replay, and Unknown-outcome handling. Duplicate delivery during cutover MUST be expected.

Storage migration MUST reconcile Event counts and identities, verify integrity and source continuity, preserve classification, retention, legal holds, attempts, leases, checkpoints, catalog metadata, dead letters, and audit lineage, and keep the old source available until verification succeeds.

Projection migration MUST build and validate a new generation before activation. Subscriber migration MUST preserve or deliberately translate inbox identities and positions without replaying unsafe side effects. Audit migration MUST preserve stronger access, retention, and tamper evidence.

No migration MAY silently reinterpret historical Event meaning, lower classification, discard unresolved Unknown outcomes, or create Domain facts from replay.

---

# 43. Implementation Baseline

The initial conforming implementation MUST provide the canonical envelope; all six categories; source transaction and outbox atomicity; publisher leases and Unknown recovery; subscriber inbox and durable idempotency; explicit ordering policy and gaps; schema catalog and validation; approved transformers; dead-letter lifecycle; authorized replay; isolated projection generations; external ingestion boundary; audit separation; logical Ports in Section 33; baseline queries and read models; safe errors; and the required test suites.

Configuration MAY set destinations, retry schedules, retention, batch sizes, lease durations, and alert thresholds. Configuration MUST NOT weaken mandatory invariants.

---

# 44. Downstream Traceability

This Specification is intended to be referenced by:

* Event API contracts
* Application and Domain implementation
* transactional outbox and inbox implementation
* publisher and subscriber adapters
* schema catalog and compatibility tooling
* replay and projection services
* external integration adapters
* audit and operational monitoring
* persistence, security, migration, and acceptance test suites

Any downstream contract that represents an Event as a command, permission, or approval; creates new Domain facts during replay; or exposes a transport, serialization, or vendor choice as Event meaning is non-conforming.
