# 0360-KnowledgeModel.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Knowledge Model                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Document ID  | DOM-0360                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| Version      | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| Owner        | Agent09 Domain Team                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md`, `docs/02-architecture/0270-DeploymentArchitecture.md`, `docs/02-architecture/0280-ExtensionArchitecture.md`, `docs/02-architecture/0290-SecurityArchitecture.md`, `docs/03-Domain/0300-DomainOverview.md`, `docs/03-Domain/0310-TaskModel.md`, `docs/03-Domain/0320-WorkflowModel.md`, `docs/03-Domain/0330-ExecutionModel.md`, `docs/03-Domain/0340-ToolModel.md`, `docs/03-Domain/0350-AgentModel.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |

---

# 1. Purpose

This document defines the Agent09 Memory and Knowledge Domain model.

It establishes:

* Memory
* Knowledge
* Knowledge Candidates
* Knowledge Entries
* Knowledge Versions
* provenance
* authority
* confidence observations
* classification
* promotion
* validation
* approval
* publication
* supersession
* conflict
* retrieval
* ranking
* indexing
* retention
* expiration
* deletion
* redaction
* archival
* relationships
* AI-derived content
* source-derived content
* Human-authored content
* operational evidence
* commands
* queries
* Domain Events
* concurrency
* persistence
* security
* audit
* invariants

The Knowledge Model is the authoritative Domain definition of how Agent09 retains, governs, and retrieves engineering information.

---

# 2. Scope

This document covers:

* Memory Scope
* Memory Entry
* Memory lifecycle
* Memory expiration
* Memory retrieval
* Knowledge Candidate lifecycle
* Knowledge Entry Aggregate
* Knowledge Version
* Knowledge provenance
* Knowledge authority
* Knowledge approval
* Knowledge publication
* Knowledge supersession
* Knowledge invalidation
* Knowledge conflict
* Knowledge relationships
* source references
* derived summaries
* AI-generated candidates
* operational lessons
* architecture knowledge
* project instructions
* Tool knowledge
* environment knowledge
* retrieval eligibility
* retrieval ranking observations
* classification
* retention
* archival
* deletion
* redaction
* audit
* concurrency
* Domain Events
* repository ports

This document does not define:

* exact vector database
* exact embedding model
* exact search engine
* exact chunking algorithm
* exact ranking algorithm
* exact storage schema
* exact document parser
* exact API payload
* exact user interface
* exact retention duration
* exact Knowledge review workflow implementation
* exact cryptographic hash algorithm
* exact indexing technology
* exact backup technology

Those details belong to Specification, API, Development, Deployment, Security, and ADR documents.

---

# 3. Knowledge Domain Intent

Agent09 distinguishes temporary working context from durable governed knowledge.

```text id="know001"
Operational Activity
    |
    v
Memory
    |
    v
Knowledge Candidate
    |
    v
Validation
    |
    v
Authority and Approval
    |
    v
Knowledge Entry
```

Memory supports current work.

Knowledge supports future work.

Neither Memory nor AI output automatically becomes authoritative.

---

# 4. Core Principle

The central rule of the Knowledge Domain is:

> Information becomes durable Knowledge only when its provenance, authority, classification, version, and lifecycle are explicit.

This prevents Agent09 from treating:

* model output
* chat history
* temporary notes
* stale observations
* failed assumptions
* search indexes
* embeddings
* Tool output
* unverified summaries

as authoritative Knowledge.

---

# 5. Memory and Knowledge Distinction

| Concern           | Memory                          | Knowledge                                          |
| ----------------- | ------------------------------- | -------------------------------------------------- |
| Purpose           | Support active or recent work   | Support durable reuse                              |
| Authority         | Non-authoritative               | Explicitly governed                                |
| Lifetime          | Bounded and expiring            | Durable according to retention                     |
| Provenance        | Required                        | Mandatory and stronger                             |
| Approval          | Usually not required            | Required according to type and policy              |
| Versioning        | Lightweight                     | Explicit versions                                  |
| Conflict handling | Limited                         | Explicit                                           |
| Retrieval scope   | Narrow and contextual           | Project or organization governed                   |
| AI output         | May be stored as derived Memory | Only as Candidate until validated                  |
| Source of truth   | No                              | May reference or represent an authoritative source |

---

# 6. Domain Overview

```text id="know002"
Task / Workflow / Execution / Reasoning
    |
    +--> Memory Entry
    |
    +--> Artifact
    |
    +--> Event
    |
    v
Knowledge Candidate
    |
    +--> Validate Provenance
    +--> Validate Content
    +--> Validate Classification
    +--> Resolve Conflict
    +--> Determine Authority
    +--> Request Approval
    |
    v
Knowledge Entry
    |
    +--> Active Version
    +--> Historical Versions
    +--> Relationships
    +--> Retrieval Indexes
```

---

# 7. Primary Domain Objects

The Knowledge Domain contains:

| Object                 | Role                                    |
| ---------------------- | --------------------------------------- |
| Memory Scope           | Defines a bounded Memory boundary       |
| Memory Entry           | Stores temporary contextual information |
| Knowledge Candidate    | Represents proposed durable Knowledge   |
| Knowledge Entry        | Aggregate Root for governed Knowledge   |
| Knowledge Version      | Immutable version of Knowledge content  |
| Provenance Record      | Identifies sources and derivation       |
| Authority Record       | Identifies why content may be trusted   |
| Knowledge Relationship | Connects related Knowledge              |
| Conflict Record        | Represents contradictory Knowledge      |
| Retrieval Observation  | Records why Knowledge was selected      |

---

# 8. Aggregate Overview

The principal Aggregates are:

| Aggregate                     | Root                           |
| ----------------------------- | ------------------------------ |
| Memory Aggregate              | `MemoryScope` or `MemoryEntry` |
| Knowledge Candidate Aggregate | `KnowledgeCandidate`           |
| Knowledge Aggregate           | `KnowledgeEntry`               |

The exact Memory Aggregate granularity may depend on persistence and scale, but Domain invariants remain unchanged.

---

# 9. Memory Scope

A Memory Scope defines the boundary within which Memory may be stored and retrieved.

Possible scopes include:

* Human
* Project
* Task
* Workflow
* Workflow Step
* Execution
* Reasoning Operation
* Tool Invocation
* Session
* Host

---

# 10. Memory Scope Identity

A Memory Scope may include:

* Memory Scope ID
* scope type
* project reference
* Task reference
* Workflow reference
* Execution reference
* Human reference
* parent scope
* classification
* retention policy
* creation timestamp
* expiration timestamp

---

# 11. Memory Scope Rules

1. Scope is explicit.
2. Project boundary is preserved.
3. cross-project retrieval is denied by default.
4. child scope cannot silently broaden parent access.
5. classification is inherited or raised.
6. expiration is explicit where required.
7. scope deletion does not automatically delete authoritative Knowledge.
8. Memory Scope does not grant authorization.
9. scope history is preserved where required.
10. secret values are prohibited.

---

# 12. Memory Entry

A Memory Entry represents bounded, non-authoritative working information.

Examples:

* recent Task summary
* current blocker
* recent Human preference
* temporary recovery note
* recent reasoning conclusion
* current repository observation
* active Workflow summary
* short-lived Tool result summary

---

# 13. Memory Entry Fields

A Memory Entry may include:

* Memory Entry ID
* Memory Scope ID
* content type
* content or Artifact reference
* source reference
* provenance
* classification
* created timestamp
* updated timestamp
* expiration timestamp
* retention policy
* derived flag
* supersession reference
* deletion state
* version

---

# 14. Memory Content Types

Possible Memory content types include:

* Observation
* Summary
* DecisionContext
* HumanPreference
* Blocker
* RecoveryNote
* RecentResult
* ExternalStateObservation
* WorkingAssumption
* ConversationSummary
* TemporaryReference

---

# 15. Memory Authority

Memory is always non-authoritative.

A Memory Entry may describe:

* an authoritative source
* a Human decision
* a Tool result
* an AI summary

However, the Memory Entry itself does not become authoritative merely by containing that information.

---

# 16. Memory Lifecycle State

The baseline Memory Entry states are:

| State        | Meaning                               |
| ------------ | ------------------------------------- |
| `Active`     | Available for normal scoped retrieval |
| `Superseded` | Replaced by a newer Memory Entry      |
| `Expired`    | Retention window ended                |
| `Deleted`    | Removed from normal retrieval         |
| `Redacted`   | Sensitive content was removed         |
| `Archived`   | Retained outside normal retrieval     |

---

# 17. Memory Lifecycle

```text id="know003"
Active
   |
   +--> Superseded
   +--> Expired
   +--> Redacted
   +--> Deleted
   +--> Archived
```

Memory normally does not return from a terminal lifecycle state to `Active`.

A new Entry is created instead.

---

# 18. Active Memory

An active Memory Entry:

* remains within retention
* is not deleted
* is within retrieval scope
* has valid classification
* may be used as non-authoritative Context

---

# 19. Superseded Memory

A Memory Entry becomes superseded when:

* a newer summary replaces it
* a blocker is resolved
* a current observation changes
* a Human preference is revised
* a Workflow state changes materially

The prior Entry remains traceable where policy requires.

---

# 20. Expired Memory

A Memory Entry becomes expired when its retention deadline passes.

Expired Memory:

* is excluded from normal retrieval
* may remain retained for audit
* may be archived
* may be deleted according to policy
* does not automatically become Knowledge

---

# 21. Deleted Memory

Deleted Memory is excluded from normal use.

Deletion may preserve:

* tombstone
* identifier
* deletion reason
* deletion actor
* deletion timestamp
* audit reference

---

# 22. Redacted Memory

Redaction removes or replaces sensitive content while preserving required traceability.

A redaction record may include:

* redaction reason
* affected fields
* actor
* timestamp
* policy
* replacement reference
* content hash before redaction where permitted

---

# 23. Memory Invariants

1. Memory is non-authoritative.
2. Memory Scope is explicit.
3. project boundary is enforced.
4. classification is explicit.
5. provenance is preserved.
6. secret values are prohibited.
7. expired Memory is excluded from normal retrieval.
8. deleted Memory is excluded.
9. superseded Memory is identified.
10. Memory does not become Knowledge automatically.
11. AI-generated Memory is marked as derived.
12. source reference is preserved.
13. stale mutation is rejected.
14. retention is explicit.
15. Human authority remains final.

---

# 24. Memory Creation

Memory may be created from:

* Human message
* Task state
* Workflow state
* Execution observation
* Tool result
* reasoning result
* Event
* Artifact
* external-system observation

Creation policy determines whether the information is useful enough to retain temporarily.

---

# 25. Memory Creation Rules

* source is explicit.
* scope is explicit.
* purpose is explicit where required.
* classification is explicit.
* retention is bounded.
* secret values are excluded.
* duplicate Memory may be merged or superseded.
* large content is referenced by Artifact.
* derived content is marked.

---

# 26. Memory Retrieval

Memory retrieval evaluates:

* requester authorization
* project scope
* Task scope
* Workflow scope
* recency
* classification
* expiration
* relevance
* source
* supersession
* purpose

---

# 27. Memory Retrieval Rules

1. expired Entry is excluded.
2. deleted Entry is excluded.
3. superseded Entry is excluded by default.
4. cross-project retrieval is denied by default.
5. classification limits are enforced.
6. Memory is labeled non-authoritative.
7. source references remain visible.
8. derived summaries remain labeled.
9. retrieval does not change authority.
10. retrieved Memory may require source verification.

---

# 28. Memory Consolidation

Multiple Memory Entries may be consolidated into a newer summary.

Consolidation records:

* source Memory Entry IDs
* consolidation policy
* derived content
* timestamp
* model or Human author
* source scope
* omissions
* content hash

The resulting summary remains Memory unless promoted through Knowledge governance.

---

# 29. Memory and Context Packages

Memory may be selected into a Context Package.

Rules:

* Memory classification is preserved.
* Memory authority is labeled.
* source provenance is retained.
* stale or expired Memory is excluded.
* authoritative source is preferred where available.
* Memory does not override authoritative Knowledge or source documents.

---

# 30. Knowledge Candidate

A Knowledge Candidate represents proposed durable information awaiting validation and authority.

A Candidate may originate from:

* Human submission
* completed Task
* completed Workflow
* validated Execution evidence
* Tool result
* reasoning result
* Memory consolidation
* source document
* architecture document
* operational incident
* recovery procedure
* external authoritative source

---

# 31. Knowledge Candidate Aggregate

## 31.1 Aggregate Root

`KnowledgeCandidate`

## 31.2 Aggregate Members

The Knowledge Candidate Aggregate may contain:

* Candidate Content
* Source Reference
* Provenance Record
* Classification Observation
* Authority Proposal
* Validation Record
* Conflict Observation
* Approval Requirement
* Candidate Transition

## 31.3 Aggregate Boundary

The Knowledge Candidate Aggregate owns:

* Candidate ID
* candidate type
* proposed content
* proposed scope
* proposed classification
* provenance
* source references
* validation state
* conflict state
* approval state observation
* candidate lifecycle
* version
* transition history

It does not own:

* Approval Aggregate state
* source Artifact content
* Task state
* Workflow state
* Knowledge Entry state
* search index
* Human identity state

---

# 32. Knowledge Candidate Responsibilities

The Candidate Aggregate is responsible for:

1. Preserving proposed content.
2. Preserving source provenance.
3. Preserving candidate type.
4. Preserving classification.
5. Tracking validation.
6. Tracking conflict observations.
7. Tracking authority proposal.
8. Tracking approval references.
9. Preventing unvalidated promotion.
10. Preventing secret-bearing promotion.
11. Preserving rejection reason.
12. Preserving version.
13. Producing Candidate Events.
14. Enforcing optimistic concurrency.
15. Preserving transition history.

---

# 33. Knowledge Candidate Identity

Every Candidate has:

* Knowledge Candidate ID
* project reference
* Candidate Type
* source scope
* correlation ID
* provenance reference
* version

Candidate identity is distinct from the eventual Knowledge Entry ID.

---

# 34. Candidate Types

Possible Candidate Types include:

* ProjectInstruction
* ArchitectureRule
* DomainRule
* DevelopmentConvention
* ToolUsageGuidance
* EnvironmentFact
* RecoveryProcedure
* OperationalLesson
* SecurityGuidance
* DecisionSummary
* SourceSummary
* KnownLimitation
* TroubleshootingProcedure
* HumanPreference
* GlossaryDefinition
* ExternalReferenceSummary

---

# 35. Candidate Lifecycle State

The baseline Candidate states are:

| State                        | Meaning                                     |
| ---------------------------- | ------------------------------------------- |
| `Created`                    | Candidate exists                            |
| `Validating`                 | Content and provenance are being validated  |
| `AwaitingConflictResolution` | Contradictory Knowledge requires resolution |
| `AwaitingAuthority`          | Authority source must be established        |
| `AwaitingApproval`           | Required approval is pending                |
| `Approved`                   | Candidate may be promoted                   |
| `Rejected`                   | Candidate will not be promoted              |
| `Expired`                    | Candidate is no longer current              |
| `Promoted`                   | Candidate became a Knowledge Version        |
| `Cancelled`                  | Candidate processing ended                  |
| `Archived`                   | Candidate removed from active views         |

---

# 36. Candidate Lifecycle

```text id="know004"
Created
   |
   v
Validating
   |
   +--> Rejected
   +--> AwaitingConflictResolution
   +--> AwaitingAuthority
   +--> AwaitingApproval
   |
   v
Approved
   |
   v
Promoted

Created / Validating / Awaiting*
   |
   +--> Expired
   +--> Cancelled
```

---

# 37. Candidate Validation

Candidate validation may include:

* required-field validation
* provenance validation
* source existence
* source version
* content integrity
* classification
* secret detection
* scope validation
* contradiction detection
* duplication detection
* authority validation
* temporal validity
* policy validation
* structure validation

---

# 38. Candidate Validation Outcomes

Possible outcomes:

* Valid
* Invalid
* Incomplete
* MissingProvenance
* MissingAuthority
* ConflictDetected
* DuplicateDetected
* SensitiveContentDetected
* SecretDetected
* Stale
* RequiresHumanReview
* RequiresApproval

---

# 39. Candidate Approval

Approval may be required for:

* project instructions
* architecture rules
* security guidance
* organization-wide Knowledge
* Human preference promotion
* AI-derived summaries
* conflict resolution
* classification lowering
* supersession of authoritative Knowledge

Approval remains owned by the Approval Aggregate.

---

# 40. Candidate Rejection

Rejection records:

* rejection reason
* actor or policy
* timestamp
* validation evidence
* conflict reference
* recommendation
* version

Rejected Candidate does not become Knowledge.

---

# 41. Candidate Expiration

A Candidate may expire because:

* source became stale
* Task context changed
* approval expired
* project version changed
* newer Candidate replaced it
* review deadline passed

Expiration preserves history.

---

# 42. Knowledge Entry Aggregate

## 42.1 Aggregate Root

`KnowledgeEntry`

## 42.2 Aggregate Members

The Knowledge Entry Aggregate may contain:

* Knowledge Version
* Provenance Record
* Authority Record
* Classification Record
* Knowledge Relationship
* Supersession Record
* Conflict Record
* Publication Record
* Review Record
* Retention Record
* Knowledge Transition

## 42.3 Aggregate Boundary

The Knowledge Entry Aggregate owns:

* Knowledge Entry ID
* Knowledge Type
* scope
* lifecycle state
* active version reference
* historical versions
* authority
* provenance
* classification
* relationships
* supersession
* review state
* retention
* version
* transition history

It does not own:

* source document content
* source Artifact lifecycle
* approval state
* search index
* embedding vectors
* external-system state
* Task state
* Workflow state

---

# 43. Knowledge Entry Responsibilities

The Knowledge Entry Aggregate is responsible for:

1. Preserving stable Knowledge identity.
2. Preserving Knowledge Type.
3. Preserving scope.
4. Managing immutable versions.
5. Selecting one active version.
6. Preserving provenance.
7. Preserving authority.
8. Preserving classification.
9. Managing relationships.
10. Managing supersession.
11. Managing conflict state.
12. Managing review requirements.
13. Managing retention.
14. Preventing silent replacement.
15. Preventing unapproved authority.
16. Producing Knowledge Events.
17. Enforcing optimistic concurrency.
18. Preserving historical readability.
19. Supporting archival and invalidation.
20. Keeping derived indexes non-authoritative.

---

# 44. Knowledge Identity

## 44.1 Knowledge Entry ID

Every Knowledge Entry has one stable Knowledge Entry ID.

The ID remains stable across:

* content revisions
* authority review
* classification change
* supersession
* archival
* reactivation

## 44.2 Knowledge Version ID

Each immutable version has its own Knowledge Version ID.

## 44.3 Identity Rules

* Entry ID identifies the durable concept.
* Version ID identifies immutable content.
* source document ID does not replace Entry ID.
* file path does not define Knowledge identity.
* title does not define identity.
* embedding ID does not define identity.
* search index ID does not define identity.

---

# 45. Knowledge Type

Baseline Knowledge Types include:

* ProjectInstruction
* ArchitectureDecision
* ArchitectureRule
* DomainDefinition
* DevelopmentConvention
* ToolCapabilityGuidance
* ToolOperationProcedure
* EnvironmentFact
* RecoveryProcedure
* TroubleshootingGuide
* SecurityPolicySummary
* OperationalLesson
* KnownLimitation
* GlossaryDefinition
* HumanPreference
* SourceSummary
* ExternalReference
* VerificationProcedure

---

# 46. Knowledge Scope

Knowledge scope may be:

* User
* Project
* Repository
* Branch
* Component
* Tool
* Environment
* Organization
* Global

## 46.1 Scope Rules

* scope is explicit.
* project Knowledge does not become global silently.
* repository Knowledge includes repository identity.
* branch-specific Knowledge is labeled.
* environment-specific Knowledge includes environment identity.
* organization-wide Knowledge requires stronger governance.
* cross-scope promotion requires validation and approval.

---

# 47. Knowledge Lifecycle State

The baseline Knowledge Entry states are:

| State         | Meaning                                                |
| ------------- | ------------------------------------------------------ |
| `Draft`       | Entry exists but has no published active version       |
| `Active`      | One approved version is available for normal retrieval |
| `UnderReview` | Active Knowledge is being reevaluated                  |
| `Conflicted`  | Contradictory authoritative information is unresolved  |
| `Deprecated`  | Still readable but discouraged for new use             |
| `Superseded`  | Replaced by another Entry or Version                   |
| `Invalidated` | No longer valid and should not be used                 |
| `Archived`    | Removed from normal retrieval                          |
| `Deleted`     | Removed according to deletion policy                   |

---

# 48. Knowledge Lifecycle

```text id="know005"
Draft
   |
   v
Active
   |
   +--> UnderReview
   |       |
   |       +--> Active
   |       +--> Conflicted
   |       +--> Deprecated
   |       +--> Invalidated
   |
   +--> Conflicted
   +--> Deprecated
   +--> Superseded
   +--> Invalidated
   +--> Archived

Deprecated
   |
   +--> Superseded
   +--> Invalidated
   +--> Archived

Superseded / Invalidated
   |
   +--> Archived
```

---

# 49. Draft Knowledge

A Knowledge Entry may be created in `Draft` before an active version is published.

Draft Knowledge:

* is not available for normal authoritative retrieval
* may be reviewed
* may receive Candidate promotion
* may be cancelled or archived

---

# 50. Active Knowledge

An active Knowledge Entry:

* has one active approved version
* has valid provenance
* has valid authority
* has valid classification
* is within retention
* is eligible for governed retrieval

---

# 51. Under Review

Knowledge enters `UnderReview` when:

* review deadline occurs
* source changes
* conflict is detected
* environment changes
* policy changes
* Human requests review
* model or Tool reports possible staleness

UnderReview Knowledge may remain retrievable with warning according to policy.

---

# 52. Conflicted Knowledge

Knowledge becomes `Conflicted` when two or more credible sources disagree and resolution is not complete.

Conflicted Knowledge:

* is clearly labeled
* preserves all conflicting sources
* does not silently choose one
* may require Human decision
* may be excluded from automated planning
* may be retrieved with conflict context

---

# 53. Deprecated Knowledge

Deprecated Knowledge:

* remains readable
* should not guide new work by default
* includes deprecation reason
* may reference replacement Knowledge
* remains available for historical traceability

---

# 54. Superseded Knowledge

Superseded Knowledge has been replaced by:

* a newer version
* another Knowledge Entry
* an authoritative source
* revised project instruction
* updated architecture decision

Superseded Knowledge remains traceable.

---

# 55. Invalidated Knowledge

Knowledge is invalidated when it is known to be wrong, unsafe, or no longer applicable.

Invalidation records:

* reason
* actor or policy
* timestamp
* evidence
* replacement reference where available

Invalidated Knowledge is excluded from normal retrieval.

---

# 56. Archived Knowledge

Archived Knowledge:

* is excluded from normal retrieval
* remains retained for history or audit
* preserves versions and provenance
* may be restored only through explicit policy

---

# 57. Deleted Knowledge

Hard deletion is exceptional.

Deletion may preserve:

* tombstone
* Entry ID
* deletion reason
* deletion actor
* timestamp
* legal or policy reference

Deletion must not silently break required provenance chains.

---

# 58. Knowledge Version

A Knowledge Version is immutable.

It includes:

* Knowledge Version ID
* Knowledge Entry ID
* version number
* content or Artifact reference
* title
* summary
* structured fields
* provenance
* authority
* classification
* source references
* content hash
* created timestamp
* created by
* approval reference
* effective period
* review deadline
* schema version

---

# 59. Version Rules

1. published version is immutable.
2. material change creates a new version.
3. version numbers are monotonic.
4. active version is explicit.
5. historical versions remain traceable.
6. approval applies to a specific version.
7. classification applies to a specific version.
8. source provenance applies to a specific version.
9. new version does not erase prior authority.
10. content hash is preserved.

---

# 60. Material Knowledge Change

A material change includes:

* meaning
* instruction
* procedure
* scope
* classification
* authority
* source basis
* safety requirement
* compatibility
* affected environment
* recommended action

Material change requires a new Knowledge Version.

---

# 61. Non-Material Metadata Change

A non-material change may include:

* spelling correction
* display label
* search synonym
* formatting
* non-authoritative tag

Metadata corrections remain auditable where relevant.

---

# 62. Provenance

Provenance identifies where Knowledge came from and how it was derived.

Possible source types:

* Human statement
* authoritative document
* architecture document
* Domain document
* ADR
* repository file
* commit
* Pull Request
* issue
* Workflow result
* Execution evidence
* Tool result
* Artifact
* Reasoning result
* external authoritative source
* Memory Entry

---

# 63. Provenance Record

A Provenance Record may include:

* Provenance ID
* source type
* source ID
* source version
* source location
* source content hash
* source authority
* derivation method
* transformation record
* created timestamp
* creator
* classification
* correlation ID

---

# 64. Provenance Rules

1. provenance is mandatory.
2. source identity is explicit.
3. source version is explicit where available.
4. derived content records transformation.
5. summaries retain source references.
6. AI-derived content identifies model provenance.
7. Tool-derived content identifies Tool provenance.
8. source deletion does not erase provenance silently.
9. missing source reduces authority.
10. provenance does not itself establish truth.

---

# 65. Direct and Derived Knowledge

## 65.1 Direct Knowledge

Direct Knowledge closely represents an authoritative source.

Examples:

* project instruction from approved document
* architecture rule from architecture document
* Tool constraint from verified specification

## 65.2 Derived Knowledge

Derived Knowledge is created through interpretation or transformation.

Examples:

* summary
* extracted checklist
* inferred compatibility rule
* AI-generated troubleshooting guidance
* synthesized recovery procedure

Derived Knowledge requires stronger validation.

---

# 66. Transformation Record

A Transformation Record may include:

* transformation type
* source references
* Human or model author
* Agent ID
* Model ID
* prompt template version
* algorithm version
* omitted content
* normalization
* timestamp
* content hash

---

# 67. Authority

Authority explains why Knowledge may guide decisions.

Authority is separate from provenance.

A source may have provenance but low authority.

---

# 68. Authority Levels

Baseline authority levels may include:

| Authority             | Meaning                                   |
| --------------------- | ----------------------------------------- |
| `Authoritative`       | Approved source of truth for its scope    |
| `ApprovedDerived`     | Derived content approved for governed use |
| `VerifiedObservation` | Verified operational fact                 |
| `Advisory`            | Useful guidance but not binding           |
| `Candidate`           | Not yet approved                          |
| `Disputed`            | Authority is contested                    |
| `Unknown`             | Authority is unresolved                   |

---

# 69. Authority Sources

Authority may derive from:

* approved project documentation
* ADR
* Human owner decision
* security policy
* verified system observation
* approved Knowledge review
* external official documentation
* contractual requirement

AI confidence is not authority.

---

# 70. Authority Record

An Authority Record may include:

* authority level
* authority source
* approver
* scope
* effective timestamp
* expiration
* rationale
* approval reference
* policy version

---

# 71. Authority Rules

1. authority is explicit.
2. AI cannot grant authority.
3. Tool success does not automatically grant authority.
4. approved source scope is preserved.
5. authority may expire.
6. authority may be revoked.
7. broader scope requires new approval.
8. disputed authority is labeled.
9. authority changes are versioned.
10. Human authority remains final.

---

# 72. AI-Derived Knowledge

AI may produce:

* summary
* candidate procedure
* risk analysis
* glossary proposal
* recovery recommendation
* classification suggestion
* conflict analysis

AI-derived content remains Candidate until validated and approved.

---

# 73. AI-Derived Knowledge Rules

1. model provenance is mandatory.
2. Context provenance is mandatory.
3. output is untrusted.
4. unsupported claims are rejected.
5. authoritative source is preferred.
6. Human approval may be required.
7. model confidence is not authority.
8. source contradictions are preserved.
9. secret-bearing output is rejected.
10. promotion is explicit.

---

# 74. Human-Authored Knowledge

Human-authored content may still require:

* provenance
* classification
* approval
* scope validation
* conflict detection
* versioning

Human authorship alone does not automatically make content globally authoritative.

---

# 75. Tool-Derived Knowledge

Tool-derived information may include:

* environment fact
* repository fact
* build result
* compatibility observation
* external-state verification
* performance metric

Tool output requires validation before Knowledge promotion.

---

# 76. Verified Observation

A Verified Observation is a fact confirmed through deterministic evidence.

Examples:

* repository HEAD commit
* operating-system version
* Tool version
* file hash
* build artifact existence
* remote branch hash

Verified Observation may still be time-bound.

---

# 77. Temporal Validity

Some Knowledge has an effective period.

Examples:

* environment state
* provider policy
* Tool version compatibility
* temporary branch rule
* deployment location
* current dependency version

Temporal fields may include:

* valid from
* valid until
* observed at
* review by
* expired at

---

# 78. Staleness

Knowledge may become stale when:

* source version changes
* review deadline passes
* environment changes
* Tool version changes
* repository branch changes
* policy changes
* external documentation changes

Staleness is explicit.

Stale Knowledge may become UnderReview, Deprecated, or Invalidated.

---

# 79. Review Policy

A Knowledge Review Policy may define:

* review interval
* review trigger
* required reviewer
* source revalidation
* authority revalidation
* conflict check
* classification check
* expiration behavior

---

# 80. Knowledge Review

A review records:

* Review ID
* Knowledge Entry ID
* Knowledge Version ID
* reviewer
* source checks
* authority checks
* classification checks
* conflict checks
* result
* timestamp
* next review date

---

# 81. Review Outcomes

Possible outcomes:

* Confirmed
* NewVersionRequired
* ConflictDetected
* Deprecated
* Invalidated
* Superseded
* ApprovalRequired
* SourceUnavailable
* HumanReviewRequired

---

# 82. Classification

Knowledge classification may include:

* Public
* Internal
* Sensitive
* Restricted
* Audit-related

Secret values are prohibited from ordinary Knowledge content.

---

# 83. Classification Rules

1. classification is explicit.
2. source classification is preserved.
3. derived Knowledge is at least as restrictive as material sources unless validated otherwise.
4. lowering classification requires authority.
5. retrieval enforces classification.
6. indexes preserve access boundaries.
7. summaries do not bypass classification.
8. cross-project promotion reevaluates classification.
9. redaction is recorded.
10. secret content is rejected or replaced with a reference.

---

# 84. Knowledge Relationships

Possible relationship types include:

* DerivedFrom
* Summarizes
* Expands
* Implements
* AppliesTo
* DependsOn
* ConflictsWith
* Supersedes
* SupersededBy
* RelatedTo
* Validates
* Invalidates
* References
* Explains
* Constrains
* Replaces

---

# 85. Relationship Record

A Knowledge Relationship may include:

* Relationship ID
* source Knowledge Entry
* target Knowledge Entry or source reference
* relationship type
* rationale
* created timestamp
* creator
* version
* classification

---

# 86. Relationship Rules

* self-relationship is prohibited where meaningless.
* relationship type is explicit.
* conflicting directional relationships are rejected.
* cross-project relationship requires authorization.
* deleted target is represented explicitly.
* supersession is directional.
* conflict relationships preserve both sides.
* relationship history is versioned.
* relationship does not transfer authority.
* cycles are validated where relationship semantics require.

---

# 87. Knowledge Conflict

A Knowledge Conflict exists when credible information disagrees materially.

Examples:

* two architecture rules conflict
* current Tool behavior conflicts with documented behavior
* two Human authorities disagree
* project instruction conflicts with organization policy
* external documentation conflicts with verified operation

---

# 88. Conflict Record

A Conflict Record may include:

* Conflict ID
* Knowledge Entry IDs
* conflicting Version IDs
* conflict type
* conflicting statements
* source authority
* scope
* severity
* detected timestamp
* detected by
* resolution state
* resolution reference

---

# 89. Conflict Types

Possible types:

* SemanticConflict
* ScopeConflict
* TemporalConflict
* AuthorityConflict
* VersionConflict
* ClassificationConflict
* ProcedureConflict
* ObservationConflict

---

# 90. Conflict Lifecycle

The baseline Conflict states are:

* Detected
* Evaluating
* AwaitingHumanDecision
* Resolved
* AcceptedAsContextual
* Superseded
* Invalidated
* Archived

---

# 91. Conflict Resolution

Possible resolution outcomes:

* one source is authoritative
* both are valid in different scopes
* both are valid in different time periods
* new Knowledge Version reconciles them
* one Entry is invalidated
* one Entry is deprecated
* conflict remains unresolved

---

# 92. Conflict Rules

1. conflict is not silently hidden.
2. both sources remain traceable.
3. AI may analyze but not decide authority.
4. authority and scope are evaluated.
5. temporal validity is evaluated.
6. Human decision may be required.
7. unresolved critical conflict blocks automated use.
8. resolution is immutable.
9. resolved conflict retains prior evidence.
10. retrieval surfaces relevant conflict warnings.

---

# 93. Duplicate Knowledge

Duplicate detection may identify:

* exact duplicate
* semantic duplicate
* overlapping scope
* older version
* derived summary of existing Knowledge

Duplicate Candidate may be:

* rejected
* merged
* linked
* converted into a new Version
* retained as a separate scoped Entry

---

# 94. Knowledge Promotion

Promotion converts an approved Candidate into:

* a new Knowledge Entry
* a new Knowledge Version
* a relationship update
* a supersession action

Promotion is explicit and transactional within the owning boundary.

---

# 95. Promotion Preconditions

Promotion requires:

* Candidate is approved
* provenance is valid
* authority is valid
* classification is valid
* secret check passes
* conflict decision is acceptable
* target scope is valid
* versioning decision is made
* expected Candidate version matches
* actor or policy is authorized

---

# 96. Promotion Outcomes

Possible promotion outcomes:

* NewEntryCreated
* NewVersionCreated
* ExistingEntryConfirmed
* CandidateMerged
* CandidateRejected
* ConflictCreated
* SupersessionCreated

---

# 97. Promotion Rules

1. Candidate content is preserved.
2. promotion actor is recorded.
3. target Entry is explicit.
4. new Version is immutable.
5. approval reference is preserved.
6. source provenance is preserved.
7. Candidate becomes `Promoted`.
8. search index update is asynchronous.
9. Knowledge authority is not inferred from index presence.
10. promotion Event is emitted.

---

# 98. Knowledge Publication

Publication makes an active Knowledge Version available for normal governed retrieval.

Publication may require:

* approval
* valid authority
* valid classification
* valid scope
* source availability
* no blocking conflict
* review schedule

---

# 99. Publication Record

A Publication Record may include:

* Publication ID
* Knowledge Entry ID
* Knowledge Version ID
* scope
* published timestamp
* publisher
* approval reference
* policy version
* retrieval eligibility

---

# 100. Publication Rules

* one active version is explicit.
* publication does not delete prior versions.
* publication scope is bounded.
* search indexes are derived.
* publication is auditable.
* invalidated version cannot be published.
* blocking conflict prevents publication.
* publication does not broaden authority.

---

# 101. Knowledge Supersession

Supersession occurs when newer Knowledge replaces older Knowledge.

Supersession may be:

* VersionSupersession
* EntrySupersession
* SourceSupersession
* PolicySupersession
* ScopeSupersession

---

# 102. Supersession Record

A Supersession Record may include:

* Supersession ID
* superseded Entry or Version
* replacement Entry or Version
* reason
* effective timestamp
* actor
* approval reference
* migration guidance

---

# 103. Supersession Rules

1. replacement is explicit.
2. reason is explicit.
3. old Knowledge remains readable.
4. default retrieval prefers replacement.
5. historical Context may still reference old Version.
6. supersession does not reinterpret history.
7. conflicting scope is resolved.
8. dependent Knowledge may require review.
9. approval is preserved.
10. supersession is auditable.

---

# 104. Knowledge Invalidation

Invalidation marks Knowledge as unsafe or incorrect.

Triggers may include:

* security issue
* proven factual error
* incompatible system change
* revoked authority
* corrupted source
* incorrect AI derivation
* invalid procedure
* legal or policy change

---

# 105. Invalidation Rules

* reason is mandatory.
* evidence is preserved.
* active retrieval stops.
* dependent Knowledge is reviewed.
* affected Workflows may receive notification.
* replacement is linked where available.
* historical references remain traceable.
* invalidation is auditable.
* AI cannot invalidate authoritative Knowledge without governed decision.
* invalidation Event is emitted.

---

# 106. Knowledge Retrieval

Retrieval selects Knowledge for:

* Human view
* Context Package construction
* planning
* reasoning
* recovery
* Tool guidance
* security review
* Knowledge review

---

# 107. Retrieval Inputs

Retrieval may consider:

* requester
* project
* Task
* reasoning purpose
* query
* Knowledge Type
* scope
* classification
* authority
* lifecycle state
* source
* freshness
* relationships
* conflict state
* version
* limit

---

# 108. Retrieval Eligibility

Knowledge is normally eligible when:

* Entry is `Active`
* active Version exists
* requester is authorized
* scope matches
* classification permits
* authority meets purpose requirement
* review is current
* no blocking conflict exists
* retention permits use

---

# 109. Retrieval Ranking

Ranking may consider:

* scope proximity
* authority
* source quality
* freshness
* textual relevance
* semantic relevance
* relationship proximity
* usage history
* Human pinning
* project priority

Ranking is derived and non-authoritative.

---

# 110. Retrieval Result

A Retrieval Result may include:

* Knowledge Entry ID
* active Version ID
* title
* summary
* Knowledge Type
* scope
* authority
* classification
* provenance summary
* source references
* lifecycle warning
* conflict warning
* relevance observation
* retrieval timestamp

---

# 111. Retrieval Rules

1. authorization is enforced.
2. classification is enforced.
3. active Version is preferred.
4. superseded Version is excluded by default.
5. invalidated Knowledge is excluded.
6. conflicted Knowledge is labeled.
7. authority is visible.
8. provenance is visible.
9. derived summaries are labeled.
10. ranking score does not imply truth.
11. index content is not authoritative.
12. source verification may be required.

---

# 112. Retrieval for Reasoning

When Knowledge is used in reasoning:

* active Version ID is preserved
* authority is included
* provenance is included
* classification is preserved
* conflict warnings are included
* scope is included
* derived status is included
* source references remain available

---

# 113. Retrieval for Execution

Execution-related retrieval should prefer:

* approved procedures
* verified environment facts
* current Tool guidance
* active security constraints
* current repository policy

Advisory Knowledge does not override Workflow or approval policy.

---

# 114. Search Index

A search index is a derived projection.

It may contain:

* tokens
* normalized text
* metadata
* embeddings
* ranking features
* relationship features

The search index is not authoritative.

---

# 115. Index Rules

1. index is derived.
2. index can be rebuilt.
3. index honors classification.
4. index honors project boundaries.
5. index excludes deleted or invalidated content.
6. stale index state is detectable.
7. index does not replace Knowledge Version.
8. embedding does not replace provenance.
9. index errors do not mutate Knowledge.
10. index access is audited where required.

---

# 116. Embeddings

Embeddings are derived search data.

Rules:

* embedding model is recorded.
* source Version ID is recorded.
* classification is preserved.
* embedding storage follows project boundaries.
* external embedding provider requires disclosure policy.
* embeddings are not authoritative.
* model change may require rebuild.
* deleted Knowledge triggers index removal.

---

# 117. Chunking

Knowledge content may be chunked for retrieval.

A chunk records:

* source Knowledge Version ID
* chunk position
* content hash
* heading or structural path
* classification
* derivation method

Chunking does not create separate authority.

---

# 118. Retrieval Observation

A Retrieval Observation may record:

* query
* selected Entry IDs
* ranking observations
* purpose
* requester
* timestamp
* Context Package reference
* omissions
* authorization decision

This supports provenance and debugging.

---

# 119. Knowledge Usage

Knowledge usage may be recorded for:

* Context construction
* reasoning
* planning
* recovery
* Human view
* Tool guidance

Usage does not increase authority automatically.

---

# 120. Feedback

Feedback may include:

* helpful
* outdated
* incorrect
* incomplete
* conflicting
* sensitive
* irrelevant

Feedback may trigger review.

Feedback does not mutate Knowledge directly.

---

# 121. Human Preference Knowledge

Human preferences may be stored as Knowledge when:

* scope is explicit
* Human identity is explicit
* preference is durable
* classification is valid
* revocation is supported
* preference does not override security policy

Examples:

* preferred output format
* preferred review style
* preferred local workflow

---

# 122. Project Instruction Knowledge

Project instructions may be authoritative when derived from:

* approved project documents
* repository instructions
* Human project owner
* governance policy

Project instructions:

* are project-scoped
* are versioned
* have precedence
* may supersede general guidance
* cannot override higher-level security policy

---

# 123. Architecture Knowledge

Architecture Knowledge may include:

* component boundaries
* dependency rules
* state ownership
* extension constraints
* security invariants
* deployment assumptions

Architecture source documents remain authoritative.

Derived summaries must reference them.

---

# 124. Domain Knowledge

Domain Knowledge may include:

* ubiquitous language
* Aggregate boundaries
* state definitions
* invariants
* policy meanings
* Event semantics

Domain documents remain authoritative for their scope.

---

# 125. Tool Knowledge

Tool Knowledge may include:

* capability usage
* compatibility
* platform requirement
* common failure
* recovery procedure
* security constraint

Tool Knowledge must distinguish:

* Tool declaration
* verified observation
* advisory guidance
* deprecated behavior

---

# 126. Environment Knowledge

Environment Knowledge may include:

* operating system
* architecture
* installed SDK
* Tool version
* repository location
* worker availability
* desktop application version

Environment Knowledge is time-bound and requires observation timestamp.

---

# 127. Recovery Knowledge

Recovery Knowledge may include:

* failure signature
* required evidence
* safe verification
* retry safety
* compensation
* Human approval requirement
* known limitations

Recovery procedures must preserve external-state safety.

---

# 128. Operational Lessons

A completed or failed Workflow may produce an Operational Lesson Candidate.

Examples:

* a Tool repeatedly times out under a certain environment
* a specific recovery procedure succeeds
* a protected branch requires a specific approval sequence
* a desktop application cannot safely run in parallel

Operational lessons require evidence and review.

---

# 129. Source Document Authority

When Knowledge is derived from an authoritative document:

* the source document remains authoritative
* the Knowledge Entry is a governed projection
* source version is preserved
* source change triggers review
* conflicting summary yields to source
* direct citation or reference is preserved

---

# 130. Knowledge and Task

A Task may:

* consume Knowledge
* create Knowledge Candidates
* reference Knowledge Entries
* trigger Knowledge review

The Task does not own Knowledge state.

Task completion does not automatically promote Knowledge.

---

# 131. Knowledge and Workflow

A Workflow may:

* retrieve procedures
* retrieve constraints
* create Operational Lesson Candidates
* produce verified evidence

The Workflow does not publish Knowledge directly.

---

# 132. Knowledge and Execution

Execution evidence may support:

* environment facts
* Tool observations
* recovery procedures
* verification procedures

Execution success alone does not make a broad rule authoritative.

---

# 133. Knowledge and Tool

Tools may:

* retrieve approved guidance
* produce observations
* produce artifacts
* report environment facts

Tools may not:

* promote Knowledge
* approve Knowledge
* set authority
* override classification
* invalidate Knowledge directly

---

# 134. Knowledge and Agent

Agents may:

* retrieve Knowledge
* summarize Knowledge
* identify conflict
* produce Candidates
* recommend supersession

Agents may not:

* grant authority
* approve publication
* hide conflict
* silently replace authoritative Knowledge
* promote output automatically

---

# 135. Knowledge and Artifact

Knowledge content may be stored:

* inline when small
* as Artifact when large
* as source document reference
* as structured fields

Artifact identity, hash, classification, and retention are preserved.

---

# 136. Knowledge and Events

Knowledge Events may trigger:

* index update
* dependent Knowledge review
* Context cache invalidation
* Human notification
* Workflow policy reevaluation

Events do not transfer Knowledge ownership.

---

# 137. Knowledge Commands

Baseline Knowledge Candidate commands include:

* CreateKnowledgeCandidate
* ValidateKnowledgeCandidate
* RecordCandidateProvenance
* RecordCandidateAuthorityProposal
* RecordCandidateConflict
* RequestKnowledgeApproval
* RecordKnowledgeApprovalObservation
* ApproveKnowledgeCandidate
* RejectKnowledgeCandidate
* ExpireKnowledgeCandidate
* CancelKnowledgeCandidate
* PromoteKnowledgeCandidate
* ArchiveKnowledgeCandidate

---

# 138. Knowledge Entry Commands

Baseline Knowledge Entry commands include:

* CreateKnowledgeEntry
* AddKnowledgeVersion
* PublishKnowledgeVersion
* StartKnowledgeReview
* ConfirmKnowledge
* RecordKnowledgeConflict
* ResolveKnowledgeConflict
* DeprecateKnowledge
* SupersedeKnowledge
* InvalidateKnowledge
* ArchiveKnowledge
* DeleteKnowledge
* RestoreArchivedKnowledge
* AddKnowledgeRelationship
* RemoveKnowledgeRelationship
* ChangeKnowledgeClassification
* ChangeKnowledgeAuthority
* ScheduleKnowledgeReview
* RecordKnowledgeUsage
* RecordKnowledgeFeedback

---

# 139. Memory Commands

Baseline Memory commands include:

* CreateMemoryScope
* AddMemoryEntry
* SupersedeMemoryEntry
* ExpireMemoryEntry
* RedactMemoryEntry
* DeleteMemoryEntry
* ArchiveMemoryEntry
* ConsolidateMemory
* CreateKnowledgeCandidateFromMemory

---

# 140. CreateMemoryEntry Command

Required inputs:

* Memory Scope ID
* content type
* content or Artifact reference
* source reference
* classification
* retention
* provenance
* correlation

Result:

* Memory Entry created in `Active`
* MemoryEntryCreated Event

---

# 141. SupersedeMemoryEntry Command

Preconditions:

* active Entry exists
* replacement Entry exists or is created
* same scope or authorized scope transition
* expected version matches

Result:

* prior Entry becomes `Superseded`
* replacement reference stored
* MemoryEntrySuperseded Event

---

# 142. CreateKnowledgeCandidate Command

Required inputs:

* Candidate Type
* proposed content
* project and scope
* source references
* provenance
* proposed classification
* proposed authority
* correlation

Result:

* Candidate created in `Created`
* KnowledgeCandidateCreated Event

---

# 143. ValidateKnowledgeCandidate Command

Validation includes:

* content structure
* provenance
* source availability
* classification
* secret detection
* conflict
* duplication
* authority
* temporal validity
* scope

Result:

* AwaitingConflictResolution
* AwaitingAuthority
* AwaitingApproval
* Approved under policy
* Rejected

---

# 144. RequestKnowledgeApproval Command

Preconditions:

* Candidate passed required validation
* approval scope is explicit
* authority proposal exists
* classification is valid
* expected version matches

Result:

* Candidate becomes `AwaitingApproval`
* approval request created through Application coordination

---

# 145. ApproveKnowledgeCandidate Command

Preconditions:

* valid approval observation
* Candidate content unchanged
* Candidate scope matches approval
* Candidate version matches
* approval unexpired

Result:

* Candidate becomes `Approved`
* KnowledgeCandidateApproved Event

---

# 146. PromoteKnowledgeCandidate Command

Preconditions:

* Candidate is `Approved`
* provenance valid
* authority valid
* classification valid
* conflict decision valid
* target Entry decision made
* expected version matches

Result:

* new Entry or Version created
* Candidate becomes `Promoted`
* KnowledgeCandidatePromoted Event

---

# 147. AddKnowledgeVersion Command

Required inputs:

* Knowledge Entry ID
* approved Candidate reference
* immutable content
* provenance
* authority
* classification
* source references
* approval reference
* expected Entry version

Result:

* new Knowledge Version created
* version number incremented
* active Version unchanged until publication

---

# 148. PublishKnowledgeVersion Command

Preconditions:

* Version exists
* approval valid
* authority valid
* classification valid
* no blocking conflict
* source valid
* expected Entry version matches

Result:

* new Version becomes active
* prior active Version becomes historical
* KnowledgeVersionPublished Event

---

# 149. StartKnowledgeReview Command

Triggers may include:

* scheduled review
* source change
* conflict
* Human request
* Tool observation
* policy change

Result:

* Entry becomes `UnderReview`
* review record created
* KnowledgeReviewStarted Event

---

# 150. RecordKnowledgeConflict Command

Preconditions:

* conflicting sources or Versions identified
* material contradiction exists
* evidence exists

Result:

* Conflict Record created
* Entry may become `Conflicted`
* KnowledgeConflictDetected Event

---

# 151. ResolveKnowledgeConflict Command

Inputs:

* Conflict ID
* resolution type
* authority decision
* scope decision
* temporal decision
* replacement or Version reference
* Human or policy actor

Result:

* conflict resolved
* Entry state updated
* KnowledgeConflictResolved Event

---

# 152. DeprecateKnowledge Command

Preconditions:

* reason exists
* replacement reference optional
* actor authorized
* expected version matches

Result:

* Entry becomes `Deprecated`
* normal retrieval receives warning
* KnowledgeDeprecated Event

---

# 153. SupersedeKnowledge Command

Preconditions:

* replacement Entry or Version exists
* scope is valid
* actor authorized
* expected version matches

Result:

* Entry becomes `Superseded`
* replacement reference stored
* KnowledgeSuperseded Event

---

# 154. InvalidateKnowledge Command

Preconditions:

* invalidation evidence exists
* actor or policy authorized
* impact evaluated
* expected version matches

Result:

* Entry becomes `Invalidated`
* normal retrieval stops
* dependent review may be triggered
* KnowledgeInvalidated Event

---

# 155. ArchiveKnowledge Command

Preconditions:

* Entry is eligible
* retention policy permits
* actor authorized where required

Result:

* Entry becomes `Archived`
* KnowledgeArchived Event

---

# 156. Knowledge Queries

Baseline queries include:

* GetKnowledgeEntry
* GetKnowledgeVersion
* GetActiveKnowledgeVersion
* GetKnowledgeHistory
* GetKnowledgeProvenance
* GetKnowledgeAuthority
* GetKnowledgeClassification
* GetKnowledgeRelationships
* GetKnowledgeConflicts
* SearchKnowledge
* SearchKnowledgeByType
* SearchKnowledgeByScope
* GetKnowledgeBySource
* GetKnowledgeByTask
* GetKnowledgeByWorkflow
* GetKnowledgeUnderReview
* GetConflictedKnowledge
* GetDeprecatedKnowledge
* GetSupersededKnowledge
* GetInvalidatedKnowledge
* GetKnowledgeReviewSchedule
* GetKnowledgeUsageHistory

---

# 157. Memory Queries

Baseline Memory queries include:

* GetMemoryEntry
* GetMemoryScope
* SearchActiveMemory
* GetTaskMemory
* GetWorkflowMemory
* GetReasoningMemory
* GetRecentMemory
* GetExpiredMemory
* GetSupersededMemory
* GetMemoryProvenance

---

# 158. Candidate Queries

Baseline Candidate queries include:

* GetKnowledgeCandidate
* GetCandidateValidation
* GetCandidateProvenance
* GetCandidateAuthorityProposal
* GetCandidateConflict
* GetCandidatesAwaitingApproval
* GetApprovedCandidates
* GetRejectedCandidates
* GetPromotedCandidates
* GetCandidatesByTask
* GetCandidatesByWorkflow

---

# 159. Domain Events

Baseline Memory Events include:

* MemoryScopeCreated
* MemoryEntryCreated
* MemoryEntrySuperseded
* MemoryEntryExpired
* MemoryEntryRedacted
* MemoryEntryDeleted
* MemoryEntryArchived
* MemoryConsolidated

Baseline Candidate Events include:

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

Baseline Knowledge Events include:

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

# 160. Event Envelope

Knowledge Domain Events include:

* Event ID
* Event type
* Event version
* Memory Entry ID where applicable
* Knowledge Candidate ID where applicable
* Knowledge Entry ID where applicable
* Knowledge Version ID where applicable
* project ID
* Task ID where applicable
* Workflow ID where applicable
* occurred timestamp
* actor or component identity
* correlation ID
* causation ID
* classification
* payload

Secret values are prohibited.

---

# 161. Knowledge Entry Version

The Knowledge Entry Aggregate uses optimistic concurrency.

The version increments for:

* lifecycle transition
* new Knowledge Version
* active Version publication
* authority change
* classification change
* relationship change
* conflict creation
* conflict resolution
* review result
* supersession
* invalidation
* archival
* deletion

---

# 162. Candidate Version

The Candidate Aggregate version increments for:

* lifecycle transition
* provenance update
* validation result
* authority proposal
* conflict observation
* approval observation
* promotion
* rejection
* expiration

---

# 163. Memory Version

Memory Entry version increments for:

* content metadata correction
* supersession
* expiration
* redaction
* deletion
* archival

Published Memory content should generally be immutable, with replacement through a new Entry.

---

# 164. Concurrency Scenarios

Concurrency risks include:

* two reviewers approve different Candidate revisions
* two Candidates create competing Versions
* publication and invalidation occur together
* source changes during review
* classification changes during retrieval
* conflict resolution and supersession race
* duplicate promotion command
* index update arrives out of order
* Memory expires during Context construction
* deletion occurs during retrieval

---

# 165. Concurrency Controls

Controls include:

* optimistic concurrency
* immutable Versions
* one active Version invariant
* Candidate version binding
* approval version binding
* idempotency key
* unique promotion record
* outbox
* inbox deduplication
* source version check
* index generation version
* review lease where required

---

# 166. Duplicate Promotion

Duplicate promotion may occur after command retry.

Rules:

* Candidate promotion is idempotent.
* existing promotion result is returned.
* conflicting target Entry is rejected.
* duplicate Version is not created.
* promotion record is preserved.

---

# 167. Transaction Boundary

A Candidate promotion transaction may include:

* Candidate transition to `Promoted`
* Knowledge Entry creation or mutation
* Knowledge Version creation
* provenance records
* authority records
* transition record
* outbox Events

Cross-Aggregate approval state remains referenced.

---

# 168. Knowledge Persistence

Knowledge persistence must preserve:

* Entry identity
* Knowledge Type
* scope
* lifecycle
* active Version
* historical Versions
* provenance
* authority
* classification
* relationships
* conflicts
* reviews
* supersession
* retention
* transition history
* version

---

# 169. Memory Persistence

Memory persistence must preserve:

* scope
* content or Artifact reference
* source reference
* provenance
* classification
* retention
* expiration
* lifecycle
* supersession
* deletion or redaction
* version

---

# 170. Candidate Persistence

Candidate persistence must preserve:

* Candidate identity
* type
* content
* source references
* provenance
* proposed authority
* classification
* validation
* conflict observations
* approval reference
* lifecycle
* promotion reference
* transition history
* version

---

# 171. Repository Ports

Application may depend on logical ports such as:

* Memory Repository
* Knowledge Candidate Repository
* Knowledge Repository
* Knowledge Search Port
* Knowledge Index Port
* Provenance Repository
* Knowledge Review Repository
* Knowledge Conflict Repository

Exact interfaces belong to later Specifications.

---

# 172. Search Adapter Boundary

Search adapters translate:

* Knowledge Versions
* metadata
* classification
* scope
* relationships

into derived searchable projections.

Search adapters do not own Knowledge state.

---

# 173. Embedding Adapter Boundary

Embedding adapters:

* consume approved text
* produce derived vectors
* preserve Version identity
* preserve classification
* preserve model provenance
* obey disclosure policy

External embedding services require explicit external disclosure controls.

---

# 174. Application Service Boundary

Application services coordinate:

* Memory capture
* Candidate creation
* source validation
* approval
* promotion
* publication
* index update
* conflict review
* dependent Knowledge review
* retrieval for Context construction

Application services do not replace Domain invariants.

---

# 175. Knowledge Security

Security controls include:

* project isolation
* authorization
* classification
* secret exclusion
* provenance
* authority
* immutable versions
* approval
* audit
* retention
* deletion policy
* external disclosure controls

---

# 176. Knowledge Authorization

Authorization may be required for:

* Candidate creation
* Candidate approval
* Knowledge publication
* authority change
* classification lowering
* cross-project relationship
* conflict resolution
* supersession
* invalidation
* deletion
* restoration
* organization-wide promotion

---

# 177. Knowledge Privacy

Knowledge records should minimize:

* personal data
* unrestricted conversation history
* private desktop content
* raw prompts
* credentials
* full sensitive Tool output
* unnecessary source duplication

References and redacted summaries are preferred where practical.

---

# 178. Secret Handling

Knowledge content must not contain plaintext secrets.

Allowed representations may include:

* secret purpose
* Secret Reference ID
* provider
* rotation requirement
* access policy

Secret values remain in Secret Store.

---

# 179. External Knowledge Sources

External sources may include:

* official vendor documentation
* standards
* package documentation
* issue trackers
* provider policy documents
* organization policy

External source use requires:

* source identity
* retrieval timestamp
* version or publication date
* authority assessment
* classification
* license or usage consideration where applicable

---

# 180. Source Availability

If a source becomes unavailable:

* Knowledge provenance remains
* content hash remains where permitted
* review may be triggered
* authority may be reduced
* Knowledge may become UnderReview
* derived content is not silently reclassified as authoritative

---

# 181. Knowledge Audit

Audit-worthy actions include:

* authority grant
* Candidate approval
* publication
* classification lowering
* conflict resolution
* supersession
* invalidation
* deletion
* restoration
* organization-wide promotion
* external-source import
* manual index override
* restricted Knowledge access

---

# 182. Retention

Retention may differ for:

* Memory
* Candidates
* active Knowledge
* superseded Versions
* invalidated Knowledge
* audit
* search indexes
* embeddings
* source Artifacts

Exact durations belong to policy.

---

# 183. Retention Rules

1. Memory retention is bounded.
2. Candidate retention is bounded.
3. active Knowledge follows project retention.
4. superseded Versions remain traceable.
5. audit retention may exceed content retention.
6. index retention follows source lifecycle.
7. deletion respects legal or project holds.
8. retention changes are auditable.
9. expired data is excluded from normal retrieval.
10. retention does not override security.

---

# 184. Archival

Archival moves Knowledge outside normal retrieval while preserving:

* identity
* Versions
* provenance
* authority
* classification
* relationships
* conflict history
* audit

Archived Knowledge may be restored only through explicit policy.

---

# 185. Deletion

Deletion may be required for:

* privacy
* legal request
* project deletion
* incorrect sensitive ingestion
* retention expiration
* security incident

Deletion must coordinate:

* source content
* derived indexes
* embeddings
* caches
* Memory
* Candidates
* audit requirements
* provenance dependencies

---

# 186. Redaction

Redaction may remove:

* personal data
* credentials
* sensitive path
* proprietary content
* unrelated source material

Redaction creates a new Version when published Knowledge content changes materially.

---

# 187. Knowledge Quality

Knowledge quality may be observed through:

* provenance completeness
* authority
* freshness
* conflict state
* review state
* source availability
* validation coverage
* Human feedback
* usage success

Quality score is advisory.

It does not replace authority.

---

# 188. Knowledge Confidence

Confidence may reflect:

* source agreement
* deterministic verification
* review status
* model-derived uncertainty
* observation freshness

Confidence is an observation.

It is not authority.

---

# 189. Knowledge Usage Safety

Before automated use, Agent09 may require:

* active state
* sufficient authority
* current review
* no blocking conflict
* scope match
* classification match
* source availability
* explicit applicability

---

# 190. Policy Precedence

Knowledge must respect policy precedence.

A typical precedence order is:

1. security and governance policy
2. project authoritative instructions
3. architecture and ADR decisions
4. Domain rules
5. approved operational procedures
6. advisory guidance
7. Memory
8. AI suggestions

Lower-precedence Knowledge cannot override higher-precedence authority.

---

# 191. Knowledge Validation Policy

A Knowledge Validation Policy evaluates:

* structure
* provenance
* source
* authority
* classification
* scope
* conflict
* duplication
* temporal validity
* secret content
* policy compliance

---

# 192. Knowledge Promotion Policy

A Knowledge Promotion Policy returns:

* CreateNewEntry
* CreateNewVersion
* Merge
* LinkOnly
* AwaitApproval
* ResolveConflict
* Reject
* Expire

---

# 193. Knowledge Authority Policy

This policy evaluates:

* source type
* source authority
* approver
* scope
* temporal validity
* derivation method
* conflict
* Human ownership

---

# 194. Knowledge Retrieval Policy

This policy evaluates:

* requester
* purpose
* scope
* classification
* authority
* lifecycle
* freshness
* conflict
* review state
* limit

---

# 195. Knowledge Conflict Policy

This policy evaluates:

* conflicting sources
* authority
* scope
* time
* project precedence
* security precedence
* required Human decision

---

# 196. Memory Retention Policy

This policy defines:

* default expiry
* extension eligibility
* deletion timing
* archival
* scope-specific limits
* sensitive-content restrictions

---

# 197. Review Policy

This policy defines:

* review interval
* trigger
* reviewer role
* source revalidation
* authority revalidation
* conflict handling
* expiration behavior

---

# 198. Domain Service Boundaries

Knowledge Domain Services may depend on:

* Memory Entries
* Candidates
* Knowledge Entries
* Versions
* provenance
* authority
* classification
* conflict records
* policy inputs
* abstract time

They do not depend directly on:

* vector database SDK
* embedding SDK
* search engine SDK
* database SDK
* provider SDK
* Tool implementation
* UI

---

# 199. Knowledge Error Model

Knowledge-specific Domain errors may include:

* MemoryEntryNotFound
* MemoryScopeViolation
* MemoryExpired
* MemoryVersionConflict
* KnowledgeCandidateNotFound
* KnowledgeCandidateVersionConflict
* KnowledgeCandidateInvalid
* KnowledgeCandidateMissingProvenance
* KnowledgeCandidateMissingAuthority
* KnowledgeCandidateConflict
* KnowledgeCandidateApprovalRequired
* KnowledgeCandidateNotPromotable
* KnowledgeEntryNotFound
* KnowledgeVersionNotFound
* KnowledgeEntryVersionConflict
* KnowledgeAuthorityInsufficient
* KnowledgeClassificationViolation
* KnowledgeConflictUnresolved
* KnowledgePublicationDenied
* KnowledgeAlreadySuperseded
* KnowledgeInvalidated
* KnowledgeArchived
* KnowledgeDeletionDenied
* KnowledgeSourceUnavailable
* KnowledgeReviewRequired

Exact contracts belong to API Specifications.

---

# 200. Knowledge Invariants

The following Knowledge invariants are mandatory.

1. Knowledge Entry ID is stable.
2. published Knowledge Version is immutable.
3. one Entry has at most one active Version.
4. provenance is mandatory.
5. authority is explicit.
6. classification is explicit.
7. AI output is not authoritative Knowledge automatically.
8. Tool output is not authoritative Knowledge automatically.
9. Memory does not become Knowledge automatically.
10. Candidate validation is required.
11. approval is scope-bound.
12. secret values are prohibited.
13. source Version is preserved.
14. superseded Knowledge remains traceable.
15. invalidated Knowledge is excluded from normal retrieval.
16. unresolved conflict is visible.
17. derived indexes are non-authoritative.
18. embeddings are non-authoritative.
19. stale mutation is rejected.
20. Human authority remains final.

---

# 201. Candidate Invariants

1. Candidate ID is stable.
2. Candidate content is preserved.
3. provenance is mandatory.
4. proposed scope is explicit.
5. proposed classification is explicit.
6. AI-derived Candidate is labeled.
7. secret-bearing Candidate is rejected.
8. unvalidated Candidate cannot promote.
9. unapproved Candidate cannot promote where approval is required.
10. conflict is not hidden.
11. promotion is idempotent.
12. rejection reason is preserved.
13. promotion reference is preserved.
14. transition history is immutable.
15. stale mutation is rejected.

---

# 202. Memory Invariants Summary

1. Memory is non-authoritative.
2. Memory Scope is explicit.
3. Memory retention is bounded.
4. expired Memory is excluded.
5. deleted Memory is excluded.
6. superseded Memory is labeled.
7. provenance is preserved.
8. classification is enforced.
9. cross-project retrieval is denied by default.
10. Memory promotion requires Candidate governance.

---

# 203. Provenance Invariants

1. source identity is explicit.
2. source version is explicit where available.
3. content hash is preserved where practical.
4. derivation method is explicit.
5. transformed content retains sources.
6. AI model provenance is preserved.
7. Tool provenance is preserved.
8. source deletion is visible.
9. provenance does not equal authority.
10. provenance history is immutable.

---

# 204. Authority Invariants

1. authority level is explicit.
2. authority source is explicit.
3. authority scope is explicit.
4. AI cannot grant authority.
5. Tool cannot grant authority.
6. authority may expire.
7. authority may be revoked.
8. authority change is versioned.
9. conflict reduces or qualifies authority.
10. Human authority remains final.

---

# 205. Retrieval Invariants

1. authorization is enforced.
2. project scope is enforced.
3. classification is enforced.
4. invalidated Knowledge is excluded.
5. superseded Knowledge is excluded by default.
6. conflict warnings are preserved.
7. authority is visible.
8. provenance is visible.
9. ranking is non-authoritative.
10. index state does not replace source state.

---

# 206. Example: Memory to Knowledge

```text id="know006"
Workflow Completes
    |
    v
Memory Entry:
"Git push required remote verification"
    |
    v
Knowledge Candidate Created
    |
    v
Evidence and Provenance Validated
    |
    v
Human Approval
    |
    v
Recovery Procedure Knowledge Published
```

---

# 207. Example: AI-Generated Candidate

```text id="know007"
Reasoning Operation Produces Recovery Advice
    |
    v
Candidate Marked AI-Derived
    |
    v
Execution Evidence Checked
    |
    v
Unsupported Claims Removed
    |
    v
Human Review
    |
    v
Approved Knowledge Version
```

---

# 208. Example: Source Document Summary

```text id="know008"
Architecture Document
    |
    v
Derived Summary Candidate
    |
    v
Source Version and Hash Preserved
    |
    v
Summary Validation
    |
    v
ApprovedDerived Knowledge
```

The architecture document remains authoritative.

---

# 209. Example: Environment Fact

```text id="know009"
Tool Observes:
.NET SDK Version
    |
    v
Verification
    |
    v
Environment Fact Candidate
    |
    v
Time-Bounded Knowledge Version
```

The observation includes timestamp and environment identity.

---

# 210. Example: Knowledge Conflict

```text id="know010"
Knowledge A:
"Push directly to main"

Knowledge B:
"Main requires approval"
    |
    v
Conflict Detected
    |
    v
Authority and Scope Review
    |
    v
Security Policy Wins
    |
    v
Knowledge A Invalidated
```

---

# 211. Example: Supersession

```text id="know011"
Tool Guidance Version 1
    |
    v
Tool Version Changes
    |
    v
New Candidate Validated
    |
    v
Knowledge Version 2 Published
    |
    v
Version 1 Superseded
```

---

# 212. Example: Stale External Knowledge

```text id="know012"
External Documentation Summary
    |
    v
Review Deadline Passes
    |
    v
Knowledge UnderReview
    |
    v
Source Rechecked
    |
    +--> Confirmed -> Active
    |
    +--> Changed -> New Version
    |
    +--> Unavailable -> Authority Reduced
```

---

# 213. Example: Memory Expiration

```text id="know013"
Task Memory Entry
    |
    v
Task Completes
    |
    v
Retention Window Ends
    |
    v
Memory Expired
    |
    +--> Delete
    |
    +--> Archive
    |
    +--> Create Knowledge Candidate Before Expiry
```

---

# 214. Example: Retrieval for Planning

```text id="know014"
Planning Context Request
    |
    v
Retrieve Active Project Instructions
    |
    v
Retrieve Architecture Rules
    |
    v
Retrieve Current Tool Guidance
    |
    v
Exclude Invalidated and Superseded Knowledge
    |
    v
Build Context Package with Provenance
```

---

# 215. Domain Test Scenarios

Required Knowledge tests should cover:

* create Memory Scope
* add Memory Entry
* reject cross-project Memory retrieval
* expire Memory
* supersede Memory
* redact Memory
* create Candidate from Memory
* create Candidate from Reasoning result
* reject missing provenance
* reject secret-bearing Candidate
* detect duplicate Candidate
* detect conflict
* request approval
* reject expired approval
* approve Candidate
* promote to new Entry
* promote to new Version
* ensure promotion idempotency
* publish Version
* preserve prior Version
* start review
* confirm Knowledge
* deprecate Knowledge
* supersede Knowledge
* invalidate Knowledge
* exclude invalidated Knowledge from retrieval
* resolve conflict
* archive Knowledge
* restore archived Knowledge
* reject stale version
* preserve authority
* preserve provenance
* rebuild index from Knowledge

---

# 216. Architecture Tests

Architecture tests should verify:

* Knowledge Domain does not reference search-engine SDKs.
* Knowledge Domain does not reference vector-database SDKs.
* Knowledge Domain does not invoke AI providers.
* Knowledge Domain does not invoke Tools.
* Memory remains distinct from Knowledge.
* Candidate remains distinct from active Knowledge.
* AI output cannot bypass Candidate validation.
* search index is not authoritative.
* embeddings are not authoritative.
* secret values do not appear in Knowledge contracts.
* source authority remains explicit.

---

# 217. Persistence Tests

Persistence tests should verify:

* Memory round trip
* Memory expiration
* Candidate round trip
* Candidate validation history
* approval reference
* promotion idempotency
* Knowledge Entry round trip
* immutable Versions
* one active Version
* provenance
* authority
* classification
* relationships
* conflicts
* review history
* supersession
* invalidation
* archival
* version conflict
* transition history
* outbox atomicity

---

# 218. Security Tests

Security tests should verify:

* cross-project retrieval denied
* restricted Knowledge access denied
* classification lowering requires authority
* secret-bearing Candidate rejected
* external embedding requires disclosure policy
* unauthorized publication denied
* unauthorized invalidation denied
* conflict cannot be hidden
* invalidated Knowledge excluded
* deleted Knowledge removed from indexes
* restricted Knowledge access audited
* AI cannot approve Knowledge

---

# 219. Recovery Tests

Recovery tests should verify:

* restart during Candidate validation
* restart during promotion
* duplicate promotion command
* publication Event redelivery
* index update failure
* stale index rebuild
* source unavailable during review
* approval expires during promotion
* concurrent conflicting Version creation
* deletion during retrieval
* partial archival
* relationship repair after restore

---

# 220. Migration Considerations

Knowledge schema evolution must preserve:

* Memory Entry IDs
* Memory Scope
* Candidate IDs
* Candidate lifecycle
* Knowledge Entry IDs
* Knowledge Version IDs
* version numbers
* active Version
* provenance
* authority
* classification
* relationships
* conflicts
* reviews
* supersession
* invalidation
* retention
* transition history

Historical authority and provenance meanings must not be silently reinterpreted.

---

# 221. Compatibility Considerations

Compatibility applies to:

* Memory states
* Candidate states
* Knowledge states
* Knowledge Types
* authority levels
* relationship types
* conflict types
* Event schemas
* command contracts
* query projections
* provenance formats
* review outcomes
* retrieval result formats

Changed semantic meaning is a breaking change.

---

# 222. Initial Implementation Baseline

The initial implementation should provide:

* Memory Scope
* Memory Entry
* Memory expiration
* Memory retrieval
* Knowledge Candidate Aggregate
* Candidate validation
* provenance
* authority proposal
* approval reference
* Candidate promotion
* Knowledge Entry Aggregate
* immutable Knowledge Versions
* one active Version
* Knowledge Types
* classification
* relationships
* conflict records
* review lifecycle
* supersession
* invalidation
* archival
* governed retrieval
* derived search index
* optimistic concurrency
* Domain Events
* repository ports
* Domain tests

---

# 223. Future Evolution

Future Knowledge capabilities may include:

* organization-wide Knowledge federation
* signed Knowledge packages
* Knowledge attestation
* automated source monitoring
* richer temporal reasoning
* policy-aware graph traversal
* multi-source consensus
* confidence calibration
* Knowledge dependency impact analysis
* automatic review scheduling
* confidential embeddings
* cross-project Knowledge sharing
* Knowledge export and import
* Knowledge lineage visualization
* retrieval quality evaluation
* governed Knowledge marketplace

These additions must preserve provenance, authority, classification, and Human authority.

---

# 224. Out of Scope

This document does not select:

* vector database
* search engine
* embedding model
* chunking algorithm
* ranking algorithm
* database
* ORM
* Event Bus
* graph database
* document parser
* exact retention periods
* exact authority scoring
* exact confidence scoring
* exact Knowledge ID format
* exact review interval
* exact archival storage
* exact backup technology

Those decisions belong to Specification, Development, Deployment, Security, Configuration, or ADR documents.

---

# 225. Traceability

## 225.1 Derived From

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

## 225.2 Referenced By

* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/`
* `docs/05-API/`
* `docs/06-Development/`
* `docs/07-ADR/`
* Memory implementation
* Knowledge Candidate implementation
* Knowledge implementation
* Context Manager
* retrieval services
* search adapters
* embedding adapters
* Knowledge persistence
* Knowledge review services
* security tests
* operations monitoring

---

# 226. References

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
* `docs/03-Domain/0370-EventModel.md`
