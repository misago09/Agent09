# 0370-EventModel.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Document     | Event Model                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| Document ID  | DOM-0370                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Version      | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| Owner        | Agent09 Domain Team                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md`, `docs/02-architecture/0270-DeploymentArchitecture.md`, `docs/02-architecture/0280-ExtensionArchitecture.md`, `docs/02-architecture/0290-SecurityArchitecture.md`, `docs/03-Domain/0300-DomainOverview.md`, `docs/03-Domain/0310-TaskModel.md`, `docs/03-Domain/0320-WorkflowModel.md`, `docs/03-Domain/0330-ExecutionModel.md`, `docs/03-Domain/0340-ToolModel.md`, `docs/03-Domain/0350-AgentModel.md`, `docs/03-Domain/0360-KnowledgeModel.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |

---

# 1. Purpose

This document defines the Agent09 Event Domain model.

It establishes:

* Domain Events
* Integration Events
* Audit Events
* Operational Events
* Event identity
* Event envelopes
* Event payloads
* Event ownership
* event production
* event publication
* outbox
* inbox
* delivery semantics
* ordering
* deduplication
* idempotency
* correlation
* causation
* schema versioning
* compatibility
* routing
* subscriptions
* replay
* recovery
* dead-letter handling
* poison Events
* retention
* archival
* deletion
* classification
* privacy
* security
* observability
* testing
* invariants

The Event Model is the authoritative Domain definition of how Agent09 represents and communicates durable facts.

---

# 2. Scope

This document covers:

* Event terminology
* Event categories
* Domain Event ownership
* Integration Event publication
* Audit Event separation
* Operational Event separation
* Event envelope fields
* Event payload rules
* Event naming
* Event versions
* Event schemas
* source Aggregate versions
* correlation and causation
* Event time
* sequencing
* partitioning
* outbox records
* inbox records
* delivery attempts
* subscriber processing
* retry
* deduplication
* dead-letter handling
* replay
* projection rebuild
* Event security
* Event classification
* Event retention
* Event archival
* Event deletion
* Event observability
* Event testing

This document does not define:

* exact Event Bus product
* exact message broker
* exact queue technology
* exact topic naming syntax
* exact serialization library
* exact database schema
* exact outbox polling implementation
* exact inbox storage technology
* exact retry delay values
* exact retention durations
* exact dead-letter queue product
* exact Event Store product
* exact tracing backend
* exact metrics backend
* exact logging framework

Those decisions belong to Specification, API, Development, Deployment, Configuration, Security, and ADR documents.

---

# 3. Event Domain Intent

An Event represents a fact that has already occurred.

An Event is not:

* a command
* a request
* an instruction
* a permission
* an approval
* a retry directive
* a Workflow Step
* a Tool Invocation
* mutable Aggregate state
* a guarantee that a subscriber processed the fact

Events communicate facts while preserving ownership boundaries.

---

# 4. Core Principle

The central Event rule is:

> An Event reports a completed state change or observation; it does not authorize another component to perform an action.

A subscriber may respond by issuing an authorized command.

The Event itself does not grant authority.

---

# 5. Event Domain Overview

```text id="event001"
Command
   |
   v
Aggregate
   |
   +--> State Change
   |
   +--> Domain Event
            |
            v
        Transactional Outbox
            |
            v
       Event Publisher
            |
            v
      Integration Event
            |
            v
        Subscriber Inbox
            |
            v
      Authorized Command
```

---

# 6. Event Categories

Agent09 distinguishes:

| Category          | Purpose                                                             |
| ----------------- | ------------------------------------------------------------------- |
| Domain Event      | Records a fact owned by one Domain Aggregate                        |
| Integration Event | Communicates a selected fact across component or process boundaries |
| Audit Event       | Records security- or governance-relevant activity                   |
| Operational Event | Reports runtime health or infrastructure observations               |
| Projection Event  | Drives derived read models where explicitly separated               |
| External Event    | Represents a normalized fact received from an external system       |

These categories may share envelope concepts but have different ownership and retention.

---

# 7. Domain Event

A Domain Event records a fact produced by a Domain Aggregate.

Examples:

* `TaskCreated`
* `TaskCompleted`
* `WorkflowStarted`
* `WorkflowStepSucceeded`
* `ExecutionAttemptTimedOut`
* `ToolInvocationSucceeded`
* `ReasoningAwaitingEscalation`
* `KnowledgeVersionPublished`

## 7.1 Domain Event Rules

* produced by the owning Aggregate
* immutable
* past tense
* associated with an Aggregate version
* created in the same logical transaction as the state change
* provider-neutral
* free of infrastructure-specific types
* not directly interpreted as permission

---

# 8. Integration Event

An Integration Event communicates selected Domain facts across boundaries.

An Integration Event may be derived from one or more Domain Events.

Examples:

* a Task became ready
* a Workflow Step became dispatchable
* an Execution reached unknown external state
* a Tool became unavailable
* a Knowledge Version was published

## 8.1 Integration Event Rules

* payload is deliberately minimized
* contract is stable
* schema is versioned
* classification is explicit
* consumer boundary is considered
* internal Aggregate details are not leaked unnecessarily
* publication is durable
* duplicate delivery is expected

---

# 9. Audit Event

An Audit Event records activity requiring stronger governance or security traceability.

Examples:

* protected branch approval used
* Frontier disclosure performed
* Tool trust changed
* Knowledge authority changed
* restricted data accessed
* privileged cancellation override performed

## 9.1 Audit Event Rules

* audit ownership is explicit
* retention may exceed normal Event retention
* access is restricted
* tamper resistance is stronger
* actor identity is mandatory
* purpose and target are explicit
* audit data is not replaced by ordinary Domain Events

---

# 10. Operational Event

An Operational Event reports runtime or infrastructure conditions.

Examples:

* worker heartbeat missed
* outbox publisher delayed
* provider endpoint unhealthy
* Tool health became stale
* projection rebuild failed
* disk capacity threshold exceeded

Operational Events do not mutate Domain state directly.

They may trigger authorized operational commands or alerts.

---

# 11. Projection Event

A Projection Event is a selected fact used to maintain read models.

It may be:

* identical to an Integration Event
* a specialized derived event
* an internal projection message

Projection Events are non-authoritative.

The source Aggregate remains authoritative.

---

# 12. External Event

An External Event represents a normalized fact received from an external system.

Examples:

* GitHub webhook
* remote worker callback
* provider request completion
* external issue update
* build service notification

External Events are untrusted until validated.

---

# 13. Event Ownership

Every Event has one owning source.

For Domain Events, the owner is normally:

* Task Aggregate
* Workflow Aggregate
* Execution Aggregate
* Tool Registration Aggregate
* Tool Invocation Aggregate
* Reasoning Operation Aggregate
* Escalation Aggregate
* Memory Aggregate
* Knowledge Candidate Aggregate
* Knowledge Entry Aggregate

---

# 14. Ownership Rules

1. One Aggregate owns the originating Domain fact.
2. Subscribers do not rewrite the source Event.
3. Subscribers do not mutate the source Aggregate directly.
4. Cross-Aggregate reactions occur through commands.
5. Integration Events do not transfer ownership.
6. Projection state is not source state.
7. Audit records do not replace Domain history.
8. External Events do not become Domain facts without validation.
9. Event replay does not create new authority.
10. ownership is visible in the envelope.

---

# 15. Event Identity

Every durable Event has a stable Event ID.

The Event ID:

* is assigned once
* is unique within Agent09 Event scope
* is opaque
* is immutable
* supports deduplication
* remains stable across redelivery
* remains stable across transport conversion
* is not reused

---

# 16. Event Type

Every Event has a stable Event Type.

Examples:

```text id="event002"
TaskCreated
WorkflowStepReady
ExecutionStateBecameUnknown
ToolInvocationSucceeded
ReasoningOperationSucceeded
KnowledgeVersionPublished
```

The Event Type identifies semantic meaning.

It does not identify the transport topic.

---

# 17. Event Naming

Event names should:

* use past tense
* describe a fact
* identify the Domain subject
* avoid infrastructure terms
* avoid commands
* avoid ambiguous abbreviations
* remain stable after publication

Good examples:

* `TaskCancellationRequested`
* `WorkflowStepQueued`
* `ExecutionAttemptFailed`
* `ToolBecameUnavailable`
* `EscalationApproved`
* `KnowledgeConflictDetected`

Poor examples:

* `CancelTask`
* `DoRetry`
* `QueueMessage`
* `UpdateRecord`
* `ProcessEvent`

---

# 18. Event Envelope

A standard Event Envelope may include:

* Event ID
* Event Type
* Event Schema Version
* Event Category
* Source Domain
* Source Aggregate Type
* Source Aggregate ID
* Source Aggregate Version
* occurred timestamp
* recorded timestamp
* actor identity
* component identity
* correlation ID
* causation ID
* project ID
* classification
* trace context
* payload content type
* payload

---

# 19. Required Envelope Fields

The minimum durable envelope should include:

* Event ID
* Event Type
* Event Schema Version
* Source Aggregate ID
* Source Aggregate Version
* occurred timestamp
* correlation ID
* classification
* payload

Additional fields are included according to category and policy.

---

# 20. Event ID Rules

1. Event ID is immutable.
2. redelivery preserves Event ID.
3. retry preserves Event ID.
4. transport conversion preserves Event ID.
5. republishing the same semantic Event preserves original Event identity or records explicit derivation.
6. replay preserves original Event ID.
7. a new Domain fact receives a new Event ID.
8. duplicate Event IDs with conflicting payloads are rejected.
9. Event ID is not a sequence number.
10. Event ID is not an Aggregate version.

---

# 21. Source Aggregate Type

The source Aggregate type identifies the Domain owner.

Examples:

* Task
* Workflow
* Execution
* ToolRegistration
* ToolInvocation
* ReasoningOperation
* Escalation
* MemoryEntry
* KnowledgeCandidate
* KnowledgeEntry

---

# 22. Source Aggregate ID

The source Aggregate ID allows:

* Event history query
* ordering within an Aggregate
* projection updates
* debugging
* causality inspection
* deduplication by source version

It does not expose storage implementation.

---

# 23. Source Aggregate Version

The source Aggregate version identifies the state version after the Event-producing mutation unless a documented alternative is used.

Rules:

* version is monotonic
* version is immutable
* version supports gap detection
* duplicate source version with conflicting Event is invalid
* version does not guarantee global ordering
* version remains independent of Event schema version

---

# 24. Event Schema Version

Event Schema Version identifies the payload contract version.

It is independent of:

* Aggregate version
* document version
* API version
* Tool version
* model version
* deployment version

---

# 25. Event Time

Agent09 distinguishes:

| Time         | Meaning                                |
| ------------ | -------------------------------------- |
| Occurred At  | When the Domain fact occurred          |
| Recorded At  | When Agent09 durably recorded it       |
| Published At | When transport publication occurred    |
| Received At  | When a subscriber received it          |
| Processed At | When a subscriber completed processing |

---

# 26. Time Rules

* timestamps use a defined absolute format
* time zone ambiguity is prohibited
* occurred time is preserved
* published time does not replace occurred time
* replay preserves original occurred time
* clock skew is observable
* subscriber processing time is separate
* timeout calculations do not rely solely on Event transport time

---

# 27. Actor Identity

An Event may record the actor responsible for the originating command or decision.

Actor categories may include:

* Human
* Application Service
* Scheduler
* Workflow Engine
* Execution Engine
* Tool Host
* Model Host
* Remote Worker
* External Integration
* Administrative Operator
* System Policy

---

# 28. Actor Rules

* Human actor identity is preserved where relevant
* AI model is not represented as authoritative Human actor
* component identity is separate from Human actor
* anonymous privileged actor is prohibited
* actor does not imply authorization was valid unless authorization evidence is referenced
* sensitive actor details are minimized

---

# 29. Component Identity

Component Identity identifies which runtime component recorded or published the Event.

Examples:

* Agent09 Host
* Workflow Engine
* Execution Engine
* Tool Host
* Model Host
* Knowledge Manager
* Remote Worker Gateway

Component identity supports observability but does not replace Domain ownership.

---

# 30. Correlation ID

A Correlation ID groups related activity.

Typical correlation scope:

* one Task
* one incoming API request
* one Human interaction
* one Workflow recovery sequence
* one external integration transaction

---

# 31. Correlation Rules

1. correlation is preserved across components.
2. child operations normally inherit correlation.
3. correlation does not grant permission.
4. correlation is not unique Event identity.
5. multiple causal chains may share one correlation.
6. sensitive data is not encoded into correlation IDs.
7. missing correlation is treated as an observability defect where required.
8. external correlation is normalized.
9. replay preserves original correlation.
10. derived operations may add secondary correlation references.

---

# 32. Causation ID

A Causation ID identifies the immediate cause.

The cause may be:

* Command ID
* Event ID
* Approval ID
* External Event ID
* administrative action ID

---

# 33. Causation Rules

* causation points to the immediate trigger
* correlation points to the broader activity
* Event caused by a Command references the Command ID
* Event caused by another Event references that Event ID
* missing cause is explicit
* one Event may record additional causal references when necessary
* causation chains support debugging and audit

---

# 34. Causal Chain Example

```text id="event003"
RequestTaskCancellation Command
    |
    v
TaskCancellationRequested Event
    |
    v
RequestWorkflowCancellation Command
    |
    v
WorkflowCancellationRequested Event
    |
    v
RequestExecutionCancellation Command
    |
    v
ExecutionCancellationRequested Event
```

Each step preserves one correlation ID and distinct causation IDs.

---

# 35. Project ID

Project ID is included when the Event belongs to project-scoped work.

Project ID supports:

* authorization
* routing
* classification
* retention
* search
* tenant isolation
* audit

Cross-project Event consumption is denied by default.

---

# 36. Classification

Every durable Event has a classification.

Possible classifications include:

* Public
* Internal
* Sensitive
* Restricted
* Audit-related

Secret values are prohibited from ordinary Event payloads.

---

# 37. Classification Rules

1. classification is explicit.
2. classification follows source data.
3. derived Event is at least as restrictive as material source unless policy permits otherwise.
4. transport routing honors classification.
5. subscribers are authorized by classification.
6. logs do not lower classification.
7. dead-letter storage preserves classification.
8. replay preserves classification.
9. classification lowering requires governed action.
10. secret content is referenced, not embedded.

---

# 38. Trace Context

Trace context may include:

* trace ID
* span ID
* parent span ID
* sampling observation
* baggage allowlist

Trace context is operational metadata.

It does not replace correlation and causation.

---

# 39. Event Payload

The payload contains the Event-specific fact.

Payload rules:

* minimal
* immutable
* versioned
* provider-neutral
* free of infrastructure-specific types
* free of secret values
* bounded in size
* references large content
* preserves required identifiers
* preserves semantic meaning

---

# 40. Payload Minimization

An Event payload should include only information required by legitimate consumers.

Prefer:

* IDs
* summaries
* state values
* classification
* evidence references
* version references

Avoid:

* full source files
* complete prompts
* screenshots
* raw Tool output
* credentials
* large artifacts
* full Aggregate snapshots unless explicitly required

---

# 41. Large Content

Large content is represented through:

* Artifact ID
* Context Package ID
* Knowledge Version ID
* result reference
* source document reference
* content hash

The Event payload should not duplicate large content.

---

# 42. Secret Exclusion

Event payloads must not contain:

* passwords
* API tokens
* private keys
* raw credentials
* secret environment values
* unrestricted Secret Store output
* signed URLs with long-lived access where avoidable

A secret reference may be included only when required and properly scoped.

---

# 43. Event Immutability

Once recorded, an Event is immutable.

Corrections are represented through:

* a new corrective Event
* a supersession Event
* a redaction record where policy requires
* a projection correction

The original Event is not silently edited.

---

# 44. Event Production

A Domain Aggregate produces Events as a result of accepted commands or Domain behavior.

Typical flow:

```text id="event004"
Validate Command
    |
    v
Apply Aggregate Mutation
    |
    v
Increment Aggregate Version
    |
    v
Create Domain Event
    |
    v
Persist State and Outbox Atomically
```

---

# 45. Production Rules

1. invalid command produces no Domain state Event.
2. Domain Event reflects completed mutation.
3. Event version matches resulting Aggregate version.
4. state and Event persistence are atomic where required.
5. Event payload reflects authoritative postcondition.
6. duplicate command does not create duplicate semantic Event unless policy requires.
7. Event creation does not perform external I/O.
8. Event creation uses Domain time abstraction.
9. Domain Event is provider-neutral.
10. Event history is preserved.

---

# 46. Transactional Outbox

The outbox preserves Events that must be published after a successful Domain transaction.

An outbox record may contain:

* Outbox Record ID
* Event Envelope
* source transaction reference
* created timestamp
* publication state
* publication attempt count
* next attempt time
* published timestamp
* transport message ID
* failure summary

---

# 47. Outbox States

The baseline outbox states are:

* Pending
* Publishing
* Published
* RetryPending
* Failed
* DeadLettered
* Archived

---

# 48. Outbox Invariants

1. source state and outbox record are committed atomically.
2. one Domain Event maps to one logical outbox record.
3. publication retry preserves Event ID.
4. publication failure does not roll back committed Domain state.
5. duplicate publication is tolerated.
6. published state is recorded.
7. failed publication remains observable.
8. dead-letter does not delete the Event.
9. classification is preserved.
10. outbox record is immutable except delivery metadata.

---

# 49. Outbox Publication

An Event Publisher:

* loads pending outbox records
* acquires publication ownership
* serializes the Event
* publishes to transport
* records result
* retries transient failure
* dead-letters terminal failure

The publisher does not change Event meaning.

---

# 50. Outbox Ownership Lease

A publisher may use a lease containing:

* Outbox Record ID
* owner instance
* lease ID
* acquired timestamp
* expiration
* renewal timestamp

Lease expiration does not prove publication failed.

Recovery must inspect transport and idempotency where possible.

---

# 51. Publication Attempt

A publication attempt records:

* attempt number
* publisher instance
* started timestamp
* completed timestamp
* transport destination
* transport result
* transport message ID
* failure category
* retry decision

Attempt numbers are monotonic.

---

# 52. Publication Failure Categories

Possible categories:

* SerializationFailure
* AuthorizationDenied
* DestinationUnavailable
* NetworkFailure
* Timeout
* RateLimited
* PayloadTooLarge
* ContractRejected
* TransportFailure
* ConfigurationFailure
* PermanentFailure
* Unknown

---

# 53. Publication Retry

Retry is allowed when:

* Event remains valid
* destination remains configured
* failure is retryable
* retention has not expired
* policy permits
* cancellation or administrative hold does not prohibit

Retry preserves Event ID and semantic payload.

---

# 54. Integration Event Derivation

An Integration Event may be:

* the Domain Event itself
* a minimized projection of one Domain Event
* a composition of multiple Domain facts
* a boundary-specific contract

Derivation records:

* source Event IDs
* transformation version
* resulting Event ID
* destination contract
* classification decision

---

# 55. Integration Event Rules

1. source Events are traceable.
2. semantic meaning is explicit.
3. destination payload is minimized.
4. schema is independently versioned.
5. classification is preserved.
6. derivation does not grant authority.
7. provider-specific details are excluded.
8. consumer-specific transport fields remain outside Domain payload.
9. breaking change requires new version.
10. derivation history is observable.

---

# 56. Event Routing

Routing may consider:

* Event Category
* Event Type
* Source Domain
* project
* classification
* destination
* consumer group
* environment
* region

Routing is an Infrastructure concern governed by Event metadata and policy.

---

# 57. Routing Rules

* unauthorized destinations are denied
* Restricted Events do not use Public routes
* project boundaries are preserved
* dead-letter routing preserves classification
* route changes do not alter Event identity
* routing failure is observable
* wildcard subscriptions are restricted
* sensitive Event types require explicit subscription

---

# 58. Subscriber

A Subscriber consumes Integration, Audit, Operational, or External Events according to an explicit subscription.

A subscriber has:

* Subscriber ID
* component identity
* subscription identity
* accepted Event types
* accepted schema versions
* project scope
* classification clearance
* processing policy

---

# 59. Subscription

A Subscription may include:

* Subscription ID
* Subscriber ID
* Event Type pattern
* schema version range
* project scope
* classification scope
* starting position
* retry policy
* dead-letter policy
* enabled state

---

# 60. Subscription Rules

1. subscription is explicit.
2. subscriber authorization is required.
3. supported versions are explicit.
4. project scope is explicit.
5. classification clearance is explicit.
6. disabled subscriber receives no new work.
7. subscription change is auditable where sensitive.
8. wildcard use is restricted.
9. subscriber does not acquire source ownership.
10. subscriber processing is idempotent.

---

# 61. Subscriber Inbox

The inbox records received Events for deduplication and processing control.

An inbox record may contain:

* Subscriber ID
* Subscription ID
* Event ID
* Event Type
* Event Schema Version
* received timestamp
* processing state
* attempt count
* processed timestamp
* result
* failure summary

---

# 62. Inbox States

The baseline inbox states are:

* Received
* Validating
* Processing
* Processed
* RetryPending
* Rejected
* Failed
* DeadLettered
* Archived

---

# 63. Inbox Invariants

1. Event ID and Subscriber ID uniquely identify logical processing.
2. duplicate delivery does not repeat accepted side effects.
3. unsupported schema is rejected explicitly.
4. classification is validated before processing.
5. processing state is durable.
6. subscriber failure does not mutate source Event.
7. processed result is preserved.
8. dead-letter preserves the original Event.
9. replay can create a separate replay processing context.
10. stale mutation is rejected.

---

# 64. Event Validation at Subscriber

Subscriber validation may include:

* envelope presence
* Event ID format
* Event Type support
* schema version support
* payload schema
* source identity
* classification
* project authorization
* signature or transport integrity
* replay context
* duplicate status

---

# 65. Unsupported Event Version

When a subscriber receives an unsupported version:

* do not guess field semantics
* reject or dead-letter according to policy
* record supported versions
* alert compatibility owners
* preserve the Event
* do not silently downgrade unless an approved transformer exists

---

# 66. Subscriber Processing

A subscriber may react by:

* updating a projection
* issuing a command
* recording an audit projection
* invalidating a cache
* scheduling recovery
* notifying a Human
* updating an operational metric

The reaction remains governed by subscriber authorization.

---

# 67. Event-to-Command Boundary

An Event may cause an Application Service to issue a command.

Example:

```text id="event005"
WorkflowStepReady Event
    |
    v
Scheduler Subscriber
    |
    v
Evaluate Scheduling Policy
    |
    v
QueueStep Command
```

The subscriber does not mutate the Workflow Aggregate directly.

---

# 68. Delivery Semantics

Agent09 assumes at-least-once delivery unless a stronger guarantee is explicitly proven.

This means:

* duplicate delivery is expected
* subscriber processing must be idempotent
* publisher may retry
* transport acknowledgment is not Domain completion
* exactly-once business effect requires Domain design, not broker marketing

---

# 69. At-Least-Once Rules

1. Event may arrive more than once.
2. Event ID remains stable.
3. subscriber deduplicates.
4. side effects use idempotency keys.
5. duplicate processing result is safe.
6. acknowledgment occurs only after durable processing policy.
7. redelivery is observable.
8. ordering may vary across partitions.
9. late Events are expected.
10. replay is distinguishable from normal delivery.

---

# 70. Exactly-Once Business Effect

Exactly-once business effect may be approximated through:

* unique business keys
* inbox deduplication
* optimistic concurrency
* idempotent commands
* transactional state and outbox
* conditional writes
* accepted-result uniqueness
* source-version checks

Transport alone does not guarantee exactly-once Domain behavior.

---

# 71. Event Ordering

Agent09 distinguishes:

* Aggregate ordering
* partition ordering
* causal ordering
* global ordering

Global total ordering is not assumed.

---

# 72. Aggregate Ordering

Events from one Aggregate should preserve source Aggregate version order.

Example:

```text id="event006"
Workflow Version 10 -> WorkflowStepReady
Workflow Version 11 -> WorkflowStepQueued
Workflow Version 12 -> WorkflowStepDispatching
```

A subscriber may detect gaps or out-of-order delivery.

---

# 73. Partition Ordering

Transport ordering may be preserved within one partition key.

Possible partition keys:

* Aggregate ID
* Workflow ID
* Task ID
* project ID

Partition choice is an infrastructure decision.

---

# 74. Causal Ordering

Causal ordering is reconstructed using:

* causation ID
* correlation ID
* source version
* timestamps
* references

Causally related Events may arrive out of order across transports.

Subscribers must handle this safely.

---

# 75. Global Ordering

Agent09 does not depend on one global Event order.

Global sequence numbers may be used for storage or replay convenience but do not define Domain causality.

---

# 76. Ordering Invariants

1. source Aggregate version is monotonic.
2. duplicate source version conflict is invalid.
3. subscriber may receive out-of-order Events.
4. gap detection is supported.
5. projection may delay application until missing Events arrive.
6. commands must revalidate current Aggregate state.
7. timestamp alone does not establish causality.
8. global ordering is not required.
9. replay preserves source order where available.
10. ordering policy is explicit per consumer.

---

# 77. Gap Detection

A subscriber may detect a gap when:

* expected source version is 15
* received source version is 17

Possible actions:

* pause source Aggregate projection
* request missing Events
* rebuild projection
* query authoritative state
* dead-letter inconsistent Event
* alert operations

The subscriber must not invent missing state.

---

# 78. Out-of-Order Event

An Event is out of order when an earlier source version arrives after a later one.

Possible handling:

* apply if projection supports commutative updates
* ignore if already represented
* store pending
* rebuild source projection
* raise conflict
* query authoritative state

---

# 79. Deduplication

Deduplication may use:

* Event ID
* Subscriber ID
* source Aggregate ID and version
* business idempotency key
* external request ID

Event ID is the primary transport-level deduplication key.

---

# 80. Deduplication Rules

1. duplicate Event ID with identical content is safe.
2. duplicate Event ID with conflicting content is a security or data-integrity defect.
3. subscriber deduplication state is durable.
4. deduplication retention covers expected redelivery window.
5. replay processing is separately identified.
6. duplicate Event does not create duplicate command effect.
7. deduplication does not hide schema incompatibility.
8. deduplication metrics are observable.
9. external Event IDs are normalized.
10. deduplication state follows classification and retention.

---

# 81. Idempotent Subscriber

An idempotent subscriber:

* recognizes duplicate Event
* returns prior compatible result
* does not duplicate side effects
* preserves processing history
* handles retry safely
* revalidates current Domain state before command issuance

---

# 82. Subscriber Command Idempotency

When a subscriber issues a command, the command may derive an idempotency key from:

* Subscriber ID
* Event ID
* command purpose
* target Aggregate ID

This prevents duplicate command effects.

---

# 83. Retry at Subscriber

Subscriber retry may occur for:

* transient database failure
* target service unavailable
* temporary lock conflict
* network failure
* rate limit
* projection dependency delay

Retry does not alter the source Event.

---

# 84. Subscriber Retry Rules

* attempt number is monotonic
* failure history is preserved
* retry delay is explicit
* non-retryable validation failure is not retried indefinitely
* authorization denial is not transient
* unsupported schema requires compatibility handling
* duplicate retry remains idempotent
* retry exhaustion is observable
* Event remains classified
* dead-letter transition is explicit

---

# 85. Poison Event

A poison Event repeatedly fails because of:

* invalid payload
* unsupported semantic content
* deterministic subscriber defect
* impossible state
* corrupted serialization
* malicious content
* incompatible schema

Poison Events require isolation.

---

# 86. Dead-Letter Record

A dead-letter record may include:

* Dead-Letter ID
* original Event Envelope
* Subscriber ID
* Subscription ID
* failure history
* first failure timestamp
* last failure timestamp
* attempt count
* classification
* resolution state
* operator notes
* replay reference

---

# 87. Dead-Letter States

The baseline states are:

* Open
* Investigating
* Corrected
* Replaying
* Resolved
* Discarded
* Archived

Discarding an Event requires explicit authority and rationale.

---

# 88. Dead-Letter Rules

1. original Event is preserved.
2. classification is preserved.
3. failure history is preserved.
4. dead-letter does not imply source Domain failure.
5. sensitive payload access is restricted.
6. correction does not silently edit original Event.
7. replay is explicit.
8. discard requires authority.
9. unresolved dead-letter is observable.
10. retention follows policy.

---

# 89. Event Correction

A malformed or semantically incorrect Event is not edited in place.

Correction may use:

* corrected replacement Event
* Event supersession record
* subscriber transformer
* projection repair
* authoritative state rebuild

Correction records the relationship to the original Event.

---

# 90. Event Replay

Replay reprocesses historical Events for a defined purpose.

Purposes include:

* projection rebuild
* subscriber recovery
* compatibility test
* audit reconstruction
* migration validation
* operational diagnosis

Replay does not create new Domain facts.

---

# 91. Replay Context

A Replay Context may include:

* Replay ID
* purpose
* Event range
* Event Type filter
* project scope
* subscriber
* starting position
* initiated by
* approval reference
* dry-run flag
* created timestamp
* state

---

# 92. Replay Rules

1. original Event IDs are preserved.
2. original occurred timestamps are preserved.
3. replay is marked explicitly.
4. subscriber side effects are disabled or idempotent.
5. replay authorization is required.
6. classification is enforced.
7. live and replay processing are distinguishable.
8. replay does not issue unsafe commands by default.
9. replay progress is observable.
10. replay outcome is auditable where sensitive.

---

# 93. Replay Modes

Possible modes:

* ProjectionOnly
* DryRun
* Validation
* SubscriberRecovery
* FullAuthorizedReplay
* MigrationTest

FullAuthorizedReplay requires stronger safeguards.

---

# 94. Projection Rebuild

A projection rebuild:

* clears or creates a new projection generation
* replays relevant Events
* validates source version continuity
* compares result
* switches active projection generation
* preserves prior generation until safe retirement

---

# 95. Projection Generation

A projection generation may include:

* Projection Name
* generation ID
* schema version
* Event range
* build timestamp
* status
* source checkpoint
* validation result

Projection generation is derived.

---

# 96. Projection States

The baseline states are:

* Creating
* Replaying
* Validating
* Ready
* Active
* Failed
* Superseded
* Archived

---

# 97. Projection Rules

1. projection is non-authoritative.
2. projection can be rebuilt.
3. source Events remain authoritative history.
4. stale projection is detectable.
5. projection version is explicit.
6. classification is preserved.
7. failed rebuild does not corrupt active generation.
8. switch is explicit.
9. projection lag is observable.
10. query clients may receive freshness metadata.

---

# 98. Event Retention

Retention may differ for:

* Domain Events
* Integration Events
* Audit Events
* Operational Events
* outbox records
* inbox records
* dead-letter records
* replay records
* projections

Exact durations belong to policy.

---

# 99. Retention Rules

1. retention is category-specific.
2. Domain history supports required traceability.
3. audit retention may be longer.
4. operational telemetry may be shorter.
5. deduplication records outlive expected redelivery.
6. dead-letter retention supports investigation.
7. retention respects legal or project holds.
8. classification is preserved during archival.
9. deletion is coordinated with derived projections.
10. retention changes are auditable where required.

---

# 100. Event Archival

Archival may move Events to lower-cost storage while preserving:

* Event ID
* Event Type
* schema version
* source identity
* occurred timestamp
* correlation
* causation
* classification
* payload integrity
* retrieval capability

---

# 101. Event Deletion

Hard deletion is exceptional.

Possible reasons:

* legal requirement
* privacy request
* retention expiration
* incorrect sensitive ingestion
* security incident
* project deletion

Deletion must consider:

* audit obligations
* source Aggregate history
* projections
* search indexes
* dead-letter copies
* replay archives
* backups
* external transport retention

---

# 102. Event Redaction

Redaction may be necessary when an Event improperly contains sensitive data.

Redaction must:

* preserve Event identity where policy requires
* record redaction action
* remove derived copies
* update projection sources
* preserve audit metadata
* avoid silent semantic alteration
* identify affected fields
* trigger security review

---

# 103. Event Integrity

Integrity controls may include:

* content hash
* message signature
* transport integrity
* storage checksum
* append-only storage
* tamper-evident chaining
* restricted mutation
* audit review

The exact mechanism belongs to Security and ADR documents.

---

# 104. Event Authenticity

External or remote Events may require:

* authenticated source
* signed message
* trusted transport
* source allowlist
* replay protection
* timestamp validation
* schema validation
* project-scope validation

Authenticated transport does not make payload semantically trusted.

---

# 105. Event Security

Security controls include:

* least-privilege publication
* least-privilege subscription
* project isolation
* classification routing
* secret exclusion
* payload minimization
* schema validation
* replay authorization
* dead-letter access control
* audit
* integrity verification
* rate limiting

---

# 106. Event Authorization

Authorization may be required for:

* publishing Integration Events
* subscribing to sensitive Event types
* replay
* dead-letter inspection
* dead-letter discard
* audit Event access
* classification lowering
* cross-project consumption
* external Event injection
* projection rebuild
* Event export
* Event deletion

---

# 107. Event Privacy

Event payloads should avoid unnecessary retention of:

* personal data
* full conversation text
* source code
* screenshots
* credentials
* full prompts
* raw provider output
* desktop content
* unrestricted file paths

References and summaries are preferred.

---

# 108. Event Export

Exporting Events outside Agent09 requires:

* purpose
* destination
* authorization
* classification review
* minimization
* redaction
* retention agreement
* audit
* encryption
* provider or recipient trust

---

# 109. Event Observability

Event observability may include:

* outbox backlog
* publication latency
* publication failure rate
* subscriber lag
* processing latency
* duplicate rate
* retry rate
* dead-letter count
* unsupported schema count
* projection lag
* replay progress
* gap count

---

# 110. Event Metrics Rules

* metrics do not expose secret payloads
* high-cardinality identifiers are controlled
* classification is considered
* metric failure does not mutate Domain state
* metrics are derived
* operational dashboards show freshness
* alert thresholds belong to configuration

---

# 111. Event Logging

Logs related to Events may include:

* Event ID
* Event Type
* source Aggregate ID
* correlation ID
* causation ID
* publication attempt
* subscriber result
* failure category

Logs should not include full sensitive payloads by default.

---

# 112. Event Tracing

Distributed traces may link:

* originating command
* Aggregate transaction
* outbox publication
* transport delivery
* inbox processing
* resulting command
* downstream Event

Trace sampling must not break Domain correlation.

---

# 113. Event Health

Event subsystem health may include:

* publisher health
* broker health
* subscriber health
* outbox delay
* inbox delay
* dead-letter growth
* storage health
* schema registry health
* replay worker health

Operational health does not alter Domain Event truth.

---

# 114. Event Schema

An Event schema defines:

* Event Type
* schema version
* required fields
* optional fields
* field meanings
* classification rules
* compatibility rules
* deprecation state

---

# 115. Schema Versioning

Schema versioning may use:

* major version for breaking change
* minor-compatible additive evolution
* explicit transformer versions
* deprecation windows

The exact numbering format belongs to Specification.

---

# 116. Compatible Changes

Typically compatible changes include:

* adding optional field with default semantics
* adding new enum value when consumers tolerate unknown values
* adding metadata
* widening non-semantic descriptive content

Compatibility must be verified, not assumed.

---

# 117. Breaking Changes

Breaking changes include:

* removing required field
* renaming field
* changing field meaning
* changing units
* changing identifier semantics
* changing classification meaning
* changing Event Type meaning
* changing ordering assumptions
* changing nullability of required fields
* changing enum interpretation

---

# 118. Schema Evolution Rules

1. Event meaning remains stable.
2. breaking change receives new schema version.
3. old Events remain readable.
4. consumers declare supported versions.
5. transformers are explicit.
6. transformers preserve provenance.
7. unknown fields are handled safely.
8. unknown enum values do not produce unsafe defaults.
9. schema deprecation is announced.
10. migration tests are required.

---

# 119. Event Transformer

An Event Transformer converts one schema version to another.

It records:

* transformer ID
* source Event Type and version
* target Event Type and version
* transformation version
* omitted fields
* derived fields
* default assumptions
* classification effect

---

# 120. Transformer Rules

* original Event remains unchanged
* transformation is deterministic where practical
* assumptions are explicit
* classification is not lowered silently
* secret data is not introduced
* provenance is preserved
* unsupported conversion fails explicitly
* transformer version is tested
* transformed Event is distinguishable
* audit may be required for sensitive transformation

---

# 121. Event Catalog

An Event Catalog provides governed metadata for Event contracts.

It may include:

* Event Type
* owner
* category
* source Aggregate
* schema versions
* classification
* consumers
* retention
* deprecation
* documentation
* compatibility status

The catalog is descriptive and governed.

---

# 122. Catalog Rules

* every published Integration Event is cataloged
* owner is explicit
* current version is explicit
* supported versions are explicit
* classification is explicit
* deprecated contracts remain visible
* consumer dependencies are traceable
* catalog does not replace runtime validation

---

# 123. Command and Event Distinction

| Command                       | Event                                   |
| ----------------------------- | --------------------------------------- |
| Requests an action            | Reports a fact                          |
| May be rejected               | Has already occurred                    |
| Usually imperative            | Past tense                              |
| Targets one owner             | May have many subscribers               |
| Carries authorization context | Does not grant authorization            |
| May produce Events            | May cause subscribers to issue commands |

---

# 124. Event and State Distinction

An Event records a transition or fact.

Current Aggregate state is obtained from:

* authoritative state storage
* Event-sourced reconstruction where explicitly designed
* validated Aggregate snapshot

A single Event does not necessarily represent the complete current state.

---

# 125. Event Sourcing

This document does not require full Event Sourcing.

Agent09 may use:

* state persistence plus Domain Events
* selective Event-sourced Aggregates
* append-only transition history
* snapshots
* outbox publication

The chosen approach must preserve stated invariants.

---

# 126. Event-Sourced Aggregate Requirements

If an Aggregate is Event-sourced:

* Event history is authoritative
* apply functions are deterministic
* Event versions are preserved
* replay is safe
* snapshots are derived
* schema evolution is explicit
* correction Events are used
* concurrency uses expected stream version
* history cannot be silently rewritten

---

# 127. State-Based Aggregate Requirements

If an Aggregate uses state persistence:

* state and outbox are atomic
* transition history is preserved where required
* optimistic concurrency is enforced
* Event version matches state version
* replay may rebuild projections but not necessarily Aggregate state
* audit requirements remain satisfied

---

# 128. Event Store

A logical Event Store may support:

* append Event
* read by Aggregate
* read by Event Type
* read by correlation
* read by time
* read by project
* replay range
* verify integrity

Exact implementation is out of scope.

---

# 129. Event Store Invariants

1. append is immutable.
2. expected version is enforced where applicable.
3. Event ID uniqueness is enforced.
4. classification is preserved.
5. ordering within stream is preserved.
6. corrupted Event is detectable.
7. deletion follows policy.
8. replay access is authorized.
9. source version gaps are visible.
10. storage failure is explicit.

---

# 130. Snapshot

A snapshot may optimize reconstruction.

A snapshot includes:

* Aggregate ID
* Aggregate version
* state representation
* schema version
* created timestamp
* content hash
* source Event position

Snapshot is derived from Event history.

---

# 131. Snapshot Rules

* snapshot does not replace Event history
* snapshot version is explicit
* invalid snapshot is discarded
* replay resumes after snapshot version
* snapshot classification matches Aggregate
* snapshot schema is versioned
* snapshot corruption is detectable
* snapshot deletion does not delete Events

---

# 132. External Event Ingestion

External Event ingestion includes:

* authenticate source
* validate envelope
* validate schema
* normalize identifiers
* validate project scope
* check replay
* deduplicate
* classify
* store inbox record
* translate to authorized command or internal Event

---

# 133. External Event Rules

1. external payload is untrusted.
2. source is authenticated where required.
3. schema is validated.
4. signature is checked where applicable.
5. replay protection is applied.
6. duplicate external Event is deduplicated.
7. external Event does not mutate Domain state directly.
8. provider-specific payload remains in adapter boundary.
9. classification is assigned.
10. original external reference is preserved.

---

# 134. Webhook Event

A webhook may include:

* provider Event ID
* provider Event Type
* delivery ID
* signature metadata
* occurred timestamp
* repository or project reference
* normalized payload reference

Webhook receipt does not imply the external claim is authoritative.

---

# 135. Remote Worker Event

Remote Worker Events may report:

* operation started
* progress
* operation completed
* operation failed
* cancellation result
* worker health
* heartbeat

Worker Events require:

* worker authentication
* operation identity
* Tool Invocation identity
* protocol version
* replay protection
* classification

---

# 136. Provider Event

Model provider Events may report:

* request accepted
* stream progress
* request completed
* request failed
* cancellation result
* usage

Provider Events remain untrusted until matched to the correct Model Invocation.

---

# 137. Tool Event

Tool-related Events may originate from:

* Tool Registration Aggregate
* Tool Invocation Aggregate
* remote Tool Worker
* local adapter

External adapter observations become Domain Events only through authorized state transitions.

---

# 138. Task Event Family

Baseline Task Events include:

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

---

# 139. Workflow Event Family

Baseline Workflow Events include:

* WorkflowCreated
* WorkflowValidationStarted
* WorkflowValidated
* WorkflowValidationFailed
* WorkflowMarkedReady
* WorkflowStarted
* WorkflowAwaitingApproval
* WorkflowAwaitingInput
* WorkflowBlocked
* WorkflowUnblocked
* WorkflowSuspensionRequested
* WorkflowSuspended
* WorkflowResumed
* WorkflowRecoveryStarted
* WorkflowRecoveryCompleted
* WorkflowReplanningStarted
* WorkflowCancellationRequested
* WorkflowCancelled
* WorkflowFailed
* WorkflowCompleted
* WorkflowSuperseded
* WorkflowArchived
* WorkflowStepCreated
* WorkflowStepEvaluated
* WorkflowStepReady
* WorkflowStepAwaitingApproval
* WorkflowStepAwaitingInput
* WorkflowStepQueued
* WorkflowStepDispatching
* WorkflowStepExecutionAttached
* WorkflowStepAwaitingVerification
* WorkflowStepRetryScheduled
* WorkflowStepRecoveryStarted
* WorkflowStepBlocked
* WorkflowStepSkipped
* WorkflowStepSucceeded
* WorkflowStepFailed
* WorkflowStepCancelled
* WorkflowStepSuperseded

---

# 140. Execution Event Family

Baseline Execution Events include:

* ExecutionCreated
* ExecutionPreparationStarted
* ExecutionPrepared
* ExecutionPreparationFailed
* ExecutionMarkedReady
* ExecutionAttemptCreated
* ExecutionToolResolved
* ExecutionToolInvocationAttached
* ExecutionAttemptStarted
* ExecutionAttemptProgressed
* ExecutionAwaitingResult
* ExecutionAwaitingVerification
* ExecutionAttemptTimedOut
* ExecutionAttemptFailed
* ExecutionAttemptCancelled
* ExecutionAttemptSucceeded
* ExecutionRetryScheduled
* ExecutionRecoveryStarted
* ExecutionRecoveryCompleted
* ExecutionExternalStateObserved
* ExecutionStateBecameUnknown
* ExecutionCancellationRequested
* ExecutionCancelled
* ExecutionFailed
* ExecutionSucceeded
* ExecutionSuspensionRequested
* ExecutionSuspended
* ExecutionResumed
* ExecutionSuperseded
* ExecutionArchived

---

# 141. Tool Event Family

Baseline Tool Events include:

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

# 142. Agent Event Family

Baseline Agent and Reasoning Events include:

* AgentRegistered
* AgentBecameAvailable
* AgentBecameDegraded
* AgentBecameUnavailable
* AgentBlocked
* AgentDeprecated
* AgentRemoved
* AgentReasoningTypeRegistered
* AgentPolicyReferenceChanged
* ReasoningOperationCreated
* ReasoningPreparationStarted
* ReasoningPrepared
* ReasoningPreparationFailed
* ReasoningMarkedReady
* ReasoningAttemptCreated
* ReasoningModelSelected
* ModelInvocationCreated
* ModelInvocationDispatchStarted
* ModelInvocationStarted
* ModelInvocationProgressed
* ModelInvocationResultReceived
* ModelInvocationTimedOut
* ModelInvocationFailed
* ModelInvocationCancelled
* ModelInvocationStateBecameUnknown
* ReasoningAwaitingValidation
* ReasoningResultValidated
* ReasoningResultRejected
* ReasoningRetryScheduled
* ReasoningAwaitingEscalation
* ReasoningEscalationAttached
* ReasoningSuspended
* ReasoningResumed
* ReasoningCancellationRequested
* ReasoningCancelled
* ReasoningFailed
* ReasoningOperationSucceeded
* ReasoningSuperseded
* ReasoningArchived

---

# 143. Escalation Event Family

Baseline Escalation Events include:

* EscalationCreated
* EscalationEvaluationStarted
* EscalationEligible
* EscalationIneligible
* EscalationApprovalRequested
* EscalationApproved
* EscalationRejected
* EscalationExpired
* DisclosurePackagePreparationStarted
* DisclosurePackageAttached
* FrontierProviderBound
* FrontierAttemptStarted
* FrontierResultReceived
* FrontierResultValidated
* EscalationStateBecameUnknown
* EscalationCancelled
* EscalationFailed
* EscalationSucceeded
* EscalationArchived

---

# 144. Knowledge Event Family

Baseline Knowledge Events include:

* MemoryScopeCreated
* MemoryEntryCreated
* MemoryEntrySuperseded
* MemoryEntryExpired
* MemoryEntryRedacted
* MemoryEntryDeleted
* MemoryEntryArchived
* MemoryConsolidated
* KnowledgeCandidateCreated
* KnowledgeCandidateValidationStarted
* KnowledgeCandidateValidated
* KnowledgeCandidateValidationFailed
* KnowledgeCandidateConflictDetected
* KnowledgeCandidateAwaitingAuthority
* KnowledgeCandidateApprovalRequested
* KnowledgeCandidateApproved
* KnowledgeCandidateRejected
* KnowledgeCandidateExpired
* KnowledgeCandidateCancelled
* KnowledgeCandidatePromoted
* KnowledgeCandidateArchived
* KnowledgeEntryCreated
* KnowledgeVersionCreated
* KnowledgeVersionPublished
* KnowledgeReviewStarted
* KnowledgeReviewCompleted
* KnowledgeConflictDetected
* KnowledgeConflictResolved
* KnowledgeAuthorityChanged
* KnowledgeClassificationChanged
* KnowledgeRelationshipAdded
* KnowledgeRelationshipRemoved
* KnowledgeDeprecated
* KnowledgeSuperseded
* KnowledgeInvalidated
* KnowledgeArchived
* KnowledgeDeleted
* KnowledgeRestored
* KnowledgeUsageRecorded
* KnowledgeFeedbackRecorded

---

# 145. Event Payload Example: TaskCompleted

A logical `TaskCompleted` payload may include:

* Task ID
* completion outcome reference
* accepted Workflow ID
* evidence references
* completed timestamp
* completion policy version
* Human acceptance reference where applicable

It should not include full artifact content.

---

# 146. Event Payload Example: WorkflowStepReady

A logical `WorkflowStepReady` payload may include:

* Workflow ID
* Workflow Step ID
* capability requirement
* priority observation
* readiness timestamp
* approval status observation
* dependency summary
* Workflow version

---

# 147. Event Payload Example: ExecutionStateBecameUnknown

A logical payload may include:

* Execution ID
* Attempt ID
* capability
* external operation reference
* side-effect classification
* idempotency classification
* uncertainty reason
* recovery recommendation
* observed timestamp

---

# 148. Event Payload Example: ToolBecameUnavailable

A logical payload may include:

* Tool ID
* Tool Instance ID
* Tool version
* unavailable capabilities
* health observation reference
* reason
* observed timestamp

---

# 149. Event Payload Example: ReasoningAwaitingEscalation

A logical payload may include:

* Reasoning Operation ID
* Agent ID
* reasoning type
* Local Attempt count
* Local failure summary reference
* requested provider class
* disclosure classification
* trigger timestamp

---

# 150. Event Payload Example: KnowledgeVersionPublished

A logical payload may include:

* Knowledge Entry ID
* Knowledge Version ID
* Knowledge Type
* scope
* authority level
* classification
* publication timestamp
* prior active Version ID
* source references

---

# 151. Event Commands

Event subsystem commands may include:

* RecordOutboxEvent
* PublishOutboxEvent
* MarkOutboxPublished
* ScheduleOutboxRetry
* DeadLetterOutboxEvent
* ReceiveIntegrationEvent
* ValidateInboxEvent
* ProcessInboxEvent
* MarkInboxProcessed
* ScheduleInboxRetry
* RejectInboxEvent
* DeadLetterInboxEvent
* CreateReplay
* StartReplay
* PauseReplay
* ResumeReplay
* CompleteReplay
* FailReplay
* ResolveDeadLetter
* ReplayDeadLetter
* DiscardDeadLetter
* CreateProjectionGeneration
* ActivateProjectionGeneration
* ArchiveProjectionGeneration

---

# 152. RecordOutboxEvent Command

Normally coordinated inside the source Aggregate transaction.

Required data:

* Event Envelope
* source transaction reference
* publication destination policy
* classification
* created timestamp

Result:

* outbox record becomes `Pending`

---

# 153. PublishOutboxEvent Command

Preconditions:

* outbox record is publishable
* publisher lease is valid
* destination exists
* classification route is valid
* expected outbox version matches

Result:

* publication attempt begins
* outbox becomes `Publishing`

---

# 154. MarkOutboxPublished Command

Preconditions:

* transport acknowledgment or verified publication evidence exists
* Event ID matches
* publication attempt matches
* expected version matches

Result:

* outbox becomes `Published`
* published timestamp and transport message ID stored

---

# 155. ScheduleOutboxRetry Command

Preconditions:

* failure is retryable
* retry limit or policy allows
* Event remains within retention
* expected version matches

Result:

* outbox becomes `RetryPending`
* next attempt time stored

---

# 156. ReceiveIntegrationEvent Command

Required data:

* Subscriber ID
* Subscription ID
* Event Envelope
* transport metadata
* received timestamp

Result:

* inbox record is created or existing duplicate is returned

---

# 157. ValidateInboxEvent Command

Validation includes:

* Event ID
* Event Type
* schema version
* payload
* source
* project
* classification
* subscription
* replay context
* duplicate status

Result:

* Processing eligibility
* Rejected
* DeadLetter required

---

# 158. MarkInboxProcessed Command

Preconditions:

* subscriber processing succeeded
* resulting command or projection transaction is durable
* inbox attempt matches
* expected version matches

Result:

* inbox becomes `Processed`
* processing result stored

---

# 159. ScheduleInboxRetry Command

Preconditions:

* failure is retryable
* attempt policy allows
* Event remains valid
* expected version matches

Result:

* inbox becomes `RetryPending`
* next attempt time stored

---

# 160. CreateReplay Command

Required data:

* replay purpose
* Event range
* Event Type filters
* project scope
* target subscriber or projection
* mode
* actor
* approval reference where required

Result:

* Replay Context created

---

# 161. ReplayDeadLetter Command

Preconditions:

* dead-letter issue resolved
* Event remains valid
* subscriber supports schema
* authorization passes
* replay mode is explicit

Result:

* new replay processing record created
* original dead-letter remains preserved

---

# 162. Event Queries

Baseline Event queries include:

* GetEvent
* GetEventsByAggregate
* GetEventsByCorrelation
* GetEventsByCausation
* GetEventsByTask
* GetEventsByWorkflow
* GetEventsByExecution
* GetEventsByTool
* GetEventsByReasoningOperation
* GetEventsByKnowledgeEntry
* GetOutboxBacklog
* GetFailedOutboxRecords
* GetSubscriberInbox
* GetSubscriberLag
* GetDeadLetters
* GetReplay
* GetReplayProgress
* GetProjectionGeneration
* GetEventSchema
* GetEventCatalogEntry

---

# 163. Event Read Models

Possible read models:

* Event Timeline
* Correlation Timeline
* Aggregate History
* Task Activity Timeline
* Workflow Activity Timeline
* Execution Attempt Timeline
* Tool Activity Timeline
* Reasoning Timeline
* Knowledge Change Timeline
* Outbox Health
* Subscriber Health
* Dead-Letter Summary
* Replay Progress
* Projection Freshness

Read models are derived.

---

# 164. Event Timeline

An Event Timeline may show:

* occurred timestamp
* Event Type
* source Aggregate
* source version
* actor
* correlation
* causation
* summary
* classification
* processing status

Timeline order may combine multiple sources and therefore must not imply strict global causality solely from timestamp order.

---

# 165. Correlation Timeline

A Correlation Timeline groups:

* commands
* Domain Events
* Integration Events
* subscriber processing
* resulting commands
* audit records
* operational observations

It helps reconstruct one Task or operation.

---

# 166. Audit Separation

Audit records should not be generated only from downstream Event transport.

Audit-critical actions should be recorded at the authoritative decision or action boundary.

Examples:

* approval use
* disclosure
* trust change
* classification lowering
* deletion
* privileged override

---

# 167. Audit Event Envelope

Audit Events may additionally require:

* Audit Record ID
* actor authentication context
* authorization decision reference
* action
* target
* purpose
* before-state summary
* after-state summary
* approval reference
* client or host identity
* tamper-evidence metadata

---

# 168. Audit Immutability

Audit Events are immutable.

Correction requires:

* corrective Audit Event
* relationship to prior Audit Event
* reviewer
* reason
* timestamp

---

# 169. Operational Event Separation

Operational Events may be high volume and short retention.

They should not be mixed with authoritative Domain Events when that would:

* increase cost unnecessarily
* obscure Domain history
* weaken retention guarantees
* expose sensitive telemetry
* create false ownership assumptions

---

# 170. Heartbeat Event

Heartbeat Events may report:

* component identity
* worker identity
* observed timestamp
* health summary
* active operation count
* protocol version

Heartbeat absence does not prove failure.

---

# 171. Progress Event

Progress Events are observational.

Examples:

* ExecutionAttemptProgressed
* ToolInvocationProgressed
* ModelInvocationProgressed
* ReplayProgressed

Progress does not establish completion.

---

# 172. Progress Event Rules

* bounded payload
* no secret content
* out-of-order tolerance
* duplicate tolerance
* stale progress detection
* terminal Event supersedes progress for outcome
* retention may be shorter
* percentage semantics are explicit

---

# 173. Event Failure Model

Event subsystem failures may include:

* EventSerializationFailed
* EventPublicationFailed
* EventDestinationUnavailable
* EventSchemaUnsupported
* EventPayloadInvalid
* EventAuthorizationDenied
* EventClassificationViolation
* EventDuplicateConflict
* EventOrderingGap
* EventSubscriberFailed
* EventRetryExhausted
* EventDeadLettered
* EventReplayFailed
* EventProjectionFailed
* EventIntegrityViolation

Exact API error contracts belong to Specifications.

---

# 174. Event Domain Invariants

The following Event invariants are mandatory.

1. Event ID is stable and unique.
2. Event is immutable.
3. Event Type represents a past fact.
4. source ownership is explicit.
5. source Aggregate version is explicit.
6. Event schema version is explicit.
7. correlation is preserved.
8. causation is preserved where known.
9. classification is explicit.
10. secret values are prohibited.
11. large content is referenced.
12. Domain state and outbox are atomic where required.
13. duplicate delivery is expected.
14. subscribers are idempotent.
15. Event does not grant authority.
16. Event does not directly mutate another Aggregate.
17. ordering is not assumed globally.
18. unsupported schema is not guessed.
19. replay is explicit.
20. Human authority remains final.

---

# 175. Domain Event Invariants

1. Domain Event is produced by the owning Aggregate.
2. Domain Event follows a successful mutation.
3. Domain Event uses past tense.
4. Domain Event is provider-neutral.
5. Domain Event source version matches Aggregate mutation.
6. invalid command produces no successful state-change Event.
7. duplicate command does not create duplicate semantic effect.
8. Domain Event creation performs no external I/O.
9. Domain Event history is immutable.
10. Domain Event does not replace current Aggregate state query.

---

# 176. Integration Event Invariants

1. Integration Event source is traceable.
2. payload is minimized.
3. schema is versioned.
4. classification is preserved.
5. destination contract is explicit.
6. duplicate delivery is tolerated.
7. consumer does not acquire source ownership.
8. provider-specific internals are excluded.
9. breaking change uses new version.
10. publication is durable.

---

# 177. Outbox Invariants Summary

1. state and outbox are atomic.
2. Event ID is preserved.
3. publication retry is idempotent.
4. publication failure does not roll back Domain state.
5. duplicate publication is safe.
6. publication attempts are monotonic.
7. dead-letter preserves Event.
8. classification is preserved.
9. lease loss triggers recovery.
10. outbox backlog is observable.

---

# 178. Inbox Invariants Summary

1. Subscriber ID and Event ID identify logical processing.
2. duplicate Event does not duplicate effect.
3. validation occurs before processing.
4. schema support is explicit.
5. classification is enforced.
6. processing result is durable.
7. retry preserves source Event.
8. dead-letter preserves Event.
9. replay is separate.
10. stale mutation is rejected.

---

# 179. Replay Invariants

1. original Event ID is preserved.
2. original occurred time is preserved.
3. replay context is explicit.
4. replay is authorized.
5. classification is enforced.
6. unsafe side effects are disabled by default.
7. replay processing is idempotent.
8. replay progress is durable.
9. replay failure is observable.
10. replay does not create new Domain facts.

---

# 180. Schema Invariants

1. Event Type meaning is stable.
2. schema version is explicit.
3. old Events remain readable.
4. breaking change uses new version.
5. transformer is explicit.
6. unknown fields are safe.
7. unknown enum values do not default unsafely.
8. classification semantics remain preserved.
9. compatibility is tested.
10. deprecation is governed.

---

# 181. Security Invariants

1. publisher is authorized.
2. subscriber is authorized.
3. project boundary is enforced.
4. classification is enforced.
5. secret values are excluded.
6. external Events are untrusted.
7. replay is authorized.
8. dead-letter access is restricted.
9. integrity violations are visible.
10. audit Events have stronger protection.

---

# 182. Example: Task Activation

```text id="event007"
ActivateTask Command
    |
    v
Task Aggregate Validates State
    |
    v
Task State: Ready -> Active
    |
    v
TaskActivated Domain Event
    |
    v
Transactional Outbox
    |
    v
TaskActivated Integration Event
    |
    v
Context Coordinator Subscriber
    |
    v
CreateContextRequest Command
```

---

# 183. Example: Workflow Step Dispatch

```text id="event008"
WorkflowStepReady Event
    |
    v
Scheduler Inbox
    |
    v
Scheduling Policy
    |
    v
QueueStep Command
    |
    v
WorkflowStepQueued Event
    |
    v
Dispatch Coordinator
```

---

# 184. Example: Duplicate Delivery

```text id="event009"
WorkflowStepReady Event
    |
    +--> Delivery 1 -> Processed
    |
    +--> Delivery 2 -> Inbox Duplicate Detected
                          |
                          v
                    Prior Result Returned
```

No duplicate queue effect occurs.

---

# 185. Example: Outbox Retry

```text id="event010"
TaskCompleted Event Stored
    |
    v
Outbox Pending
    |
    v
Broker Unavailable
    |
    v
Outbox RetryPending
    |
    v
Broker Recovers
    |
    v
Event Published
```

The Task remains completed throughout.

---

# 186. Example: Subscriber Failure

```text id="event011"
KnowledgeVersionPublished Event
    |
    v
Search Index Subscriber
    |
    v
Index Service Failure
    |
    v
Inbox RetryPending
    |
    v
Retry Succeeds
    |
    v
Projection Updated
```

Knowledge publication is not rolled back.

---

# 187. Example: Poison Event

```text id="event012"
Integration Event Received
    |
    v
Payload Schema Invalid
    |
    v
Repeated Deterministic Failure
    |
    v
Dead-Lettered
    |
    v
Operator Investigation
```

---

# 188. Example: Projection Gap

```text id="event013"
Received Aggregate Version 20
Expected Version 19
    |
    v
Gap Detected
    |
    v
Pause Aggregate Projection
    |
    v
Retrieve Missing Event or Rebuild
```

The projection does not invent version 19.

---

# 189. Example: Replay

```text id="event014"
New Projection Schema
    |
    v
Create Replay Context
    |
    v
Replay Historical Knowledge Events
    |
    v
Validate New Projection
    |
    v
Activate New Generation
```

No new Knowledge Domain Events are created.

---

# 190. Example: Unknown Execution State

```text id="event015"
ExecutionStateBecameUnknown Event
    |
    v
Recovery Coordinator Subscriber
    |
    v
Evaluate Recovery Policy
    |
    v
StartExecutionRecovery Command
```

The Event does not itself declare retry permission.

---

# 191. Example: Tool Unavailable

```text id="event016"
ToolBecameUnavailable Event
    |
    +--> Capability Catalog Projection Updated
    |
    +--> Active Execution Recovery Evaluation
    |
    +--> Operational Alert
```

Each subscriber owns its reaction.

---

# 192. Example: Escalation Approval

```text id="event017"
EscalationApproved Event
    |
    v
Disclosure Coordinator
    |
    v
Validate Approval Scope
    |
    v
PrepareDisclosurePackage Command
```

Approval scope is revalidated before disclosure.

---

# 193. Example: Knowledge Invalidation

```text id="event018"
KnowledgeInvalidated Event
    |
    +--> Search Index Removes Active Entry
    |
    +--> Context Cache Invalidated
    |
    +--> Dependent Knowledge Review Requested
```

The source Knowledge Aggregate remains authoritative.

---

# 194. Example: External GitHub Event

```text id="event019"
GitHub Webhook
    |
    v
Authenticate Signature
    |
    v
Validate Delivery ID
    |
    v
Normalize External Event
    |
    v
Subscriber Inbox
    |
    v
Issue Authorized Command
```

---

# 195. Example: Late Event

```text id="event020"
ExecutionAttemptFailed Event
    |
    v
Later ExecutionSucceeded Event Already Processed
    |
    v
Source Version Check
    |
    v
Late Failure Stored as Historical
    |
    v
Current Success Not Overwritten
```

---

# 196. Domain Test Scenarios

Required Event tests should cover:

* create Domain Event after mutation
* reject Event creation for invalid mutation
* preserve Event ID
* preserve Aggregate version
* preserve correlation
* preserve causation
* reject secret-bearing payload
* persist state and outbox atomically
* publish outbox Event
* retry transient publication failure
* preserve Event ID across retry
* handle duplicate publication
* create subscriber inbox record
* deduplicate duplicate delivery
* reject unsupported schema
* enforce classification
* process Event idempotently
* retry subscriber failure
* dead-letter poison Event
* replay dead-letter
* detect Aggregate version gap
* handle out-of-order Event
* rebuild projection
* preserve original timestamps during replay
* reject unauthorized replay
* handle duplicate Event ID conflict
* transform compatible schema
* reject unsafe schema downgrade
* archive Event
* redact sensitive Event through governed process

---

# 197. Architecture Tests

Architecture tests should verify:

* Domain Events contain no Infrastructure SDK types.
* Domain Event creation performs no external I/O.
* subscribers do not mutate source Aggregates directly.
* Events do not grant approval.
* Events do not grant Tool permission.
* Domain state and outbox are coordinated.
* inbox deduplication is present.
* provider-specific external Event types remain in adapters.
* Audit Events remain distinct from ordinary telemetry.
* projection stores are non-authoritative.
* replay does not produce new Domain facts.

---

# 198. Persistence Tests

Persistence tests should verify:

* Event append
* Event ID uniqueness
* Aggregate version ordering
* outbox round trip
* outbox state transitions
* inbox round trip
* inbox deduplication
* dead-letter persistence
* replay context persistence
* projection generation persistence
* classification preservation
* retention metadata
* transition history
* lease conflict
* atomic outbox transaction

---

# 199. Security Tests

Security tests should verify:

* unauthorized publisher denied
* unauthorized subscriber denied
* cross-project consumption denied
* Restricted Event routing enforced
* secret-bearing payload rejected
* external Event signature validated
* replay attack rejected
* dead-letter access restricted
* audit Event tamper detected
* classification lowering denied
* unauthorized replay denied
* Event export requires approval
* duplicate Event conflict raises integrity alert

---

# 200. Recovery Tests

Recovery tests should verify:

* Host restart with Pending outbox
* Host restart during publication
* broker acknowledgment lost
* duplicate publication after restart
* subscriber restart during processing
* inbox retry after restart
* dead-letter replay after correction
* projection rebuild after failure
* lease expiration
* missing Event gap recovery
* out-of-order Event reconciliation
* Event Store temporary outage
* schema registry outage
* corrupted snapshot fallback

---

# 201. Performance Tests

Performance tests may evaluate:

* Event publication throughput
* outbox backlog recovery
* subscriber throughput
* duplicate handling
* projection lag
* replay throughput
* dead-letter growth
* storage query performance
* correlation timeline performance

Performance optimization must not weaken correctness.

---

# 202. Compatibility Tests

Compatibility tests should verify:

* old Event version remains readable
* additive optional field is tolerated
* unknown safe field is ignored
* unknown enum value is handled safely
* transformer preserves semantics
* breaking field removal is rejected
* classification is preserved
* source version is preserved
* replay across versions succeeds where supported
* deprecated consumer receives warning

---

# 203. Migration Considerations

Event schema evolution must preserve:

* Event ID
* Event Type
* source Aggregate ID
* source Aggregate version
* occurred timestamp
* correlation
* causation
* classification
* payload meaning
* source provenance
* outbox and inbox identity
* dead-letter history
* replay history

Historical Event meaning must not be silently reinterpreted.

---

# 204. Transport Migration

When changing transport technology:

* Event contracts remain stable
* Event IDs remain stable
* outbox state is preserved
* subscriber positions are migrated
* duplicate delivery is expected
* ordering assumptions are revalidated
* classification routes are verified
* dead-letter records are preserved
* replay capability is tested

---

# 205. Storage Migration

When changing Event storage:

* Event integrity is verified
* Event count is reconciled
* source version continuity is checked
* content hashes are validated where available
* classifications are preserved
* retention metadata is preserved
* replay tests are run
* old storage remains available until verification completes

---

# 206. Initial Implementation Baseline

The initial implementation should provide:

* Domain Event base contract
* Integration Event base contract
* Audit Event base contract
* Event Envelope
* Event ID
* Event Type
* schema version
* source Aggregate identity
* source Aggregate version
* occurred timestamp
* correlation ID
* causation ID
* project ID
* classification
* payload minimization
* transactional outbox
* Event publisher
* subscriber inbox
* idempotent processing
* retry
* dead-letter handling
* basic replay
* projection rebuild support
* schema compatibility tests
* Event repository ports
* observability
* security tests

---

# 207. Future Evolution

Future Event capabilities may include:

* Event contract registry
* automated compatibility enforcement
* signed Event envelopes
* tamper-evident Event chains
* cross-region replication
* organization-wide Event federation
* confidential Event routing
* policy-driven Event transformation
* event lineage visualization
* automated dead-letter diagnosis
* deterministic subscriber simulation
* Event contract generation
* stronger causal graph reconstruction
* selective Event-sourced Aggregates
* Event archive verification
* remote attestation for worker Events

These additions must preserve Event immutability, ownership, classification, and Human authority.

---

# 208. Out of Scope

This document does not select:

* Kafka
* RabbitMQ
* Azure Service Bus
* NATS
* Redis Streams
* database outbox implementation
* Event Store product
* schema registry product
* serialization format
* topic syntax
* queue naming
* exact partition key
* exact retry count
* exact retry delay
* exact retention duration
* exact archive storage
* exact tracing backend
* exact metrics backend
* exact signature algorithm

Those decisions belong to Specification, Development, Deployment, Configuration, Security, or ADR documents.

---

# 209. Traceability

## 209.1 Derived From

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
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`

## 209.2 Referenced By

* `docs/04-Specification/`
* `docs/05-API/`
* `docs/06-Development/`
* `docs/07-ADR/`
* Event implementation
* transactional outbox
* Event publisher
* subscriber inbox
* integration adapters
* audit subsystem
* projection services
* replay services
* schema compatibility tests
* security tests
* operational monitoring

---

# 210. References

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
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
