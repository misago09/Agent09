# 0450-AgentSpecification.md

---

# Document Metadata

| Field                 | Value                                                                                                                                                                                                                                                                                                                                                                                               |
| --------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document              | Agent Specification                                                                                                                                                                                                                                                                                                                                                                                 |
| Document ID           | SPEC-0450                                                                                                                                                                                                                                                                                                                                                                                           |
| Version               | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                               |
| Status                | Draft                                                                                                                                                                                                                                                                                                                                                                                               |
| Owner                 | Agent09 Specification Team                                                                                                                                                                                                                                                                                                                                                                          |
| Primary Domain Source | `docs/03-Domain/0350-AgentModel.md`                                                                                                                                                                                                                                                                                                                                                                 |
| Depends On            | `AGENTS.md`, `docs/04-Specification/0400-SpecificationOverview.md`, `docs/04-Specification/0410-TaskSpecification.md`, `docs/04-Specification/0420-WorkflowSpecification.md`, `docs/04-Specification/0430-ExecutionSpecification.md`, `docs/04-Specification/0440-ToolSpecification.md`, Architecture documents `0210`-`0290`, Domain documents `0300`-`0370` |
| Contextual Source     | `Agent09_Custom_GPT_Handoff.md`                                                                                                                                                                                                                                                                                                                                                                  |
| Last Updated          | 2026-07-30                                                                                                                                                                                                                                                                                                                                                                                          |

---

# 1. Purpose

This document defines implementation-ready behavioral contracts for Agent Registration, Reasoning Operation, Model Invocation, and Frontier Escalation in Agent09.

It specifies:

* Aggregate ownership, identities, versions, states, transitions, and invariants
* Agent, Reasoning, and Escalation Application Services
* complete command, query, Event, policy, Repository, and Integration Port families
* provider-neutral model selection, invocation, normalization, validation, and acceptance
* Local First reasoning and governed Frontier escalation
* Context, approval, disclosure, Artifact, and external provider boundary behavior
* retry, timeout, cancellation, recovery, `Unknown`, duplicate, stale, conflicting, and late-response behavior
* security, classification, prompt injection, context poisoning, secrets, Human authority, provenance, audit, persistence, and observability
* concurrency, leases, idempotency, outbox, inbox, read models, errors, acceptance, tests, migration, and compatibility

This Specification translates `0350-AgentModel.md` without redefining its Domain meaning.

---

# 2. Scope

This document covers:

* governed Agent role registration and lifecycle
* one Reasoning Operation across one or more monotonic Attempts
* one provider-neutral Model Invocation per Attempt
* Local, Private Remote, Frontier, Test, and unresolved provider-category observations
* immutable Context Package references and prompt-construction provenance
* candidate and accepted Reasoning Results
* one Escalation associated with a Reasoning Operation according to policy
* scope-bound approval observations and immutable Disclosure Package references
* restart and distributed-coordinator recovery
* authoritative Aggregate state and derived operational projections

---

# 3. Non-Goals

This document does not define:

* a concrete model, model vendor, provider, inference runtime, provider SDK, or agent framework
* prompt text, prompt templates, message layout, sampling settings, tokenizer behavior, or routing algorithm
* provider request or response payloads
* serialized API, Event, result, prompt, or persistence schemas
* database tables, ORM mappings, queue, Event Bus, timer, lease, or Artifact Store technology
* exact timeout, retry, token, cost, concurrency, retention, or page-size values
* Context Package, Approval Aggregate, Disclosure Package, Artifact, Task, Workflow, Execution, Tool, Memory, or Knowledge internals
* planning algorithms, Tool invocation, UI layout, API routes, or deployment topology

These concerns belong to their owning Specifications, API, Configuration, Development, Deployment, Security, or ADR documents.

---

# 4. Upstream Traceability

## 4.1 Primary Source

* `docs/03-Domain/0350-AgentModel.md`

## 4.2 Architecture Sources

* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`

## 4.3 Related Domain Sources

* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`

## 4.4 Specification Sources

* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/04-Specification/0420-WorkflowSpecification.md`
* `docs/04-Specification/0430-ExecutionSpecification.md`
* `docs/04-Specification/0440-ToolSpecification.md`

## 4.5 Contextual Source

* `Agent09_Custom_GPT_Handoff.md`

The handoff provides historical project context but is not a normative dependency of this Specification.

---

# 5. Normative Language and Terms

`MUST`, `MUST NOT`, `SHOULD`, `SHOULD NOT`, and `MAY` have the meanings defined by `0400-SpecificationOverview.md`.

Agent is a governed reasoning role, not a model process or authority. Attempt is one concrete reasoning effort. Model Invocation is one request to one selected model deployment. Candidate Result is normalized but unaccepted model output. Accepted Result is a validated, immutable provider-neutral Reasoning Result. Local First means an eligible Local path precedes external Frontier disclosure unless a stricter approved policy requires otherwise. `Unknown` means the provider outcome cannot currently be determined and is neither success nor failure.

---

# 6. Ownership and Component Boundaries

## 6.1 Reasoning Engine

The Reasoning Engine is the exclusive core boundary for model-provider access. It MUST own Agent Registration, Reasoning Operation, and Escalation coordination and MUST use inner provider-neutral contracts.

It MUST NOT:

* mutate Task, Workflow, Execution, Approval, Context, Disclosure Package, Artifact, Memory, Knowledge, Tool, or provider-owned state
* expose provider SDK types to Domain, Application, API, Events, persistence, or callers
* grant approval, lower classification, broaden disclosure, or accept output as Human authority
* invoke a Tool, Tool Host, Tool Invocation Port, shell, filesystem, process, repository write, or external engineering capability

## 6.2 Allowed Execution Path

The only allowed path from reasoning output to an external side effect is:

```text
Accepted Reasoning Result
    |
    v
Application and Planning Validation
    |
    v
Workflow Decision
    |
    v
Execution
    |
    v
Tool Host and Tool Invocation
```

Architecture tests MUST fail any direct Agent-to-Tool, model-to-Tool, provider-to-Tool, or Reasoning-Application-Service-to-Tool dependency.

---

# 7. Aggregate Contracts

## 7.1 Agent Registration Aggregate

`AgentRegistration` MUST authoritatively own Agent ID, role, purpose, lifecycle, supported reasoning types, expected input classes and result contracts, capability requirements, Local First and provider policy references, validation, retry, escalation and disclosure policy references, registration version, and transition history.

It MUST NOT own model or provider runtime state, credentials, Context content, approval state, Task or Workflow state, Tool state, or Knowledge authority.

## 7.2 Reasoning Operation Aggregate

`ReasoningOperation` MUST authoritatively own Reasoning Operation ID, Agent and reasoning type binding, Task and optional Workflow, Step and Execution references, immutable request, Context Package ID and version reference, state, Attempts, Model Invocation entities or their owned records, provider and model observations, cancellation intent, timeout observations, failures, retries, candidate results, validation records, accepted result, escalation reference, version, and transition history.

It MUST NOT own Context Package content, provider-health authority, model-process state, approval state, Disclosure Package content, Artifact content or lifecycle, or Task, Workflow, Execution, Tool, Memory, or Knowledge state.

## 7.3 Escalation Aggregate

`Escalation` MUST authoritatively own Escalation ID, Reasoning Operation reference, state, trigger, Local failure summary, requested purpose, requested provider class and disclosure scope, approval binding observation, Disclosure Package reference, Frontier provider binding, Frontier Attempts and invocation references, outcome, expiration observations, version, and transition history.

It MUST NOT own Approval Aggregate state, Context or Disclosure Package content, provider state, accepted Reasoning Result, or Task state.

## 7.4 Model Invocation Entity

Each Model Invocation MUST belong to exactly one Attempt and record stable invocation and request identities, selected provider and model observations, deployment reference, immutable input reference after dispatch, deadline, external request identity where known, state, progress observations, normalized output reference, usage observation, and normalized failure.

---

# 8. Identity, Version, and Common Invariants

Requirement ID: `SPEC-0450-INV-001`.

The implementation MUST enforce:

1. Aggregate, Attempt, Invocation, result, validation, and escalation identities are unique, stable, and immutable.
2. Agent identity is provider-neutral and grants no permission.
3. Every Reasoning Operation belongs to one Agent role and one explicit reasoning type.
4. Every normal Attempt uses one immutable Context Package ID and version.
5. At most one Attempt and one Model Invocation are active per Reasoning Operation.
6. Attempt numbers are monotonic, start at one, and are never reused.
7. Retry creates a new Attempt; provider-internal retries remain observations of the same Invocation unless they create a new external request under the provider contract.
8. Terminal Attempt and Invocation outcomes are immutable; late reconciliation is append-only evidence.
9. At most one Accepted Result exists and it MUST have passed required validation.
10. Candidate, partial, streaming, Local, and Frontier output is untrusted.
11. Local First is enforced and Frontier use requires an active, valid Escalation.
12. Cancellation, timeout, rejection, failure, and `Unknown` remain distinct.
13. Secrets and provider credentials are prohibited from ordinary reasoning data.
14. Provenance is mandatory for acceptance.
15. No reasoning state transition changes another Aggregate's authoritative state.
16. Every successful mutation increments only the target Aggregate version.
17. Every mutation and required outbox record is committed atomically.
18. Human authority remains final.

---

# 9. Agent Registration State Contract

## 9.1 States

| State         | Meaning                                                | New work |
| ------------- | ------------------------------------------------------ | -------- |
| `Registered`  | Definition exists but is not yet available             | Denied   |
| `Available`   | Eligible requests may be accepted                      | Allowed  |
| `Degraded`    | Only policy-eligible requests may be accepted          | Limited  |
| `Unavailable` | Normal requests cannot start                           | Denied   |
| `Blocked`     | Security or governance prohibits use                   | Denied   |
| `Deprecated`  | Historical use remains readable; new work is denied    | Denied   |
| `Removed`     | Registration is inactive but historical identity stays | Denied   |

## 9.2 Transitions

Requirement ID: `SPEC-0450-STATE-001`.

| From          | Allowed targets                                                              |
| ------------- | ---------------------------------------------------------------------------- |
| `Registered`  | `Available`, `Degraded`, `Unavailable`, `Blocked`, `Deprecated`, `Removed`   |
| `Available`   | `Degraded`, `Unavailable`, `Blocked`, `Deprecated`, `Removed`                |
| `Degraded`    | `Available`, `Unavailable`, `Blocked`, `Deprecated`, `Removed`               |
| `Unavailable` | `Available`, `Degraded`, `Blocked`, `Deprecated`, `Removed`                  |
| `Blocked`     | `Available`, `Degraded`, `Unavailable`, `Deprecated`, `Removed`              |
| `Deprecated`  | `Removed`                                                                    |

Unlisted transitions MUST return `InvalidAgentTransition`. Unblocking uses the command appropriate to the resulting availability state and requires policy authorization. `Removed` is terminal. Availability MUST consider lifecycle, reasoning-type support, eligible model availability, provider policy, classification, and project policy, but provider health MUST remain a separate time-bound observation.

---

# 10. Reasoning Operation State Contract

## 10.1 States

| State                | Required meaning                                                          |
| -------------------- | ------------------------------------------------------------------------- |
| `Created`            | Immutable request identity exists                                         |
| `Preparing`          | Agent, Context, policy, classification, budget, and contract are checked  |
| `Ready`              | A new Attempt may start                                                   |
| `SelectingModel`     | Eligible model paths are being evaluated                                  |
| `Invoking`           | An Invocation is being created or dispatched                              |
| `Running`            | One Invocation is active                                                  |
| `AwaitingResult`     | Completion or final response collection remains pending                   |
| `AwaitingValidation` | A candidate result exists and requires validation                         |
| `RetryPending`       | A new permitted Attempt is delayed or awaits coordination                 |
| `AwaitingEscalation` | Local path lacks an accepted result and escalation evaluation is required |
| `Escalating`         | An attached Escalation is active                                          |
| `Suspended`          | Operation is durably paused and no new Invocation may start               |
| `Cancelling`         | Durable cancellation is propagating or being reconciled                   |
| `Unknown`            | Terminal historical uncertainty; provider outcome cannot currently be determined |
| `Cancelled`          | Cancellation completed without an accepted result                         |
| `Failed`             | No accepted result can be produced under allowed policy                   |
| `Succeeded`          | Exactly one validated result was accepted                                 |
| `Superseded`         | A newer operation made this one inapplicable                              |
| `Archived`           | Terminal history is excluded from active views                            |

## 10.2 Transitions

Requirement ID: `SPEC-0450-STATE-002`.

| From                 | Allowed targets                                                                                                                     |
| -------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `Created`            | `Preparing`, `Cancelling`, `Cancelled`, `Failed`, `Superseded`                                                                      |
| `Preparing`          | `Ready`, `Suspended`, `Cancelling`, `Failed`, `Superseded`                                                                          |
| `Ready`              | `SelectingModel`, `Suspended`, `Cancelling`, `Failed`, `Superseded`                                                                 |
| `SelectingModel`     | `Invoking`, `RetryPending`, `AwaitingEscalation`, `Suspended`, `Cancelling`, `Failed`, `Superseded`                                  |
| `Invoking`           | `Running`, `AwaitingResult`, `AwaitingValidation`, `RetryPending`, `AwaitingEscalation`, `Unknown`, `Cancelling`, `Failed`, `Superseded` |
| `Running`            | `AwaitingResult`, `AwaitingValidation`, `RetryPending`, `AwaitingEscalation`, `Unknown`, `Suspended`, `Cancelling`, `Failed`, `Superseded` |
| `AwaitingResult`     | `AwaitingValidation`, `RetryPending`, `AwaitingEscalation`, `Unknown`, `Suspended`, `Cancelling`, `Failed`, `Superseded`             |
| `AwaitingValidation` | `Succeeded`, `RetryPending`, `AwaitingEscalation`, `Suspended`, `Cancelling`, `Failed`, `Superseded`                                 |
| `RetryPending`       | `Ready`, `SelectingModel`, `AwaitingEscalation`, `Suspended`, `Cancelling`, `Failed`, `Superseded`                                   |
| `AwaitingEscalation` | `Escalating`, `Suspended`, `Cancelling`, `Cancelled`, `Failed`, `Superseded`                                                         |
| `Escalating`         | `AwaitingValidation`, `RetryPending`, `Unknown`, `Suspended`, `Cancelling`, `Failed`, `Superseded`                                   |
| `Suspended`          | `Preparing`, `Ready`, `SelectingModel`, `RetryPending`, `AwaitingEscalation`, `Escalating`, `Cancelling`, `Failed`, `Superseded`     |
| `Cancelling`         | `Cancelled`, `Unknown`, `Failed`                                                                                                    |
| `Cancelled`          | `Archived`                                                                                                                          |
| `Failed`             | `Archived`                                                                                                                          |
| `Succeeded`          | `Archived`                                                                                                                          |
| `Superseded`         | `Archived`                                                                                                                          |

Unlisted transitions MUST return `InvalidReasoningTransition`. Direct `Running` to `Succeeded` is prohibited; normalization and required validation MUST occur first. `Superseded` MUST NOT conceal active or uncertain provider work. `Archived` is retention state, not deletion.

`0350-AgentModel.md` defines Reasoning `Unknown`, terminal `Unknown` Attempt and Invocation outcomes, and late-result reconciliation, but it does not define an outgoing Reasoning `Unknown` transition or a command that authorizes resumption or acceptance from that state. The baseline therefore gives Reasoning `Unknown` no outgoing transition, including archival. Evidence processing MAY append observations and a normalized candidate associated with the original terminal Attempt and Invocation, but MUST NOT rewrite their outcomes or move the Reasoning Operation to `AwaitingValidation` or `Succeeded`. Acceptance requires a candidate from a new nonterminal Attempt; enabling such an Attempt in the same Reasoning Operation requires an upstream Domain command and transition. Until then, Application coordination MUST keep the operation `Unknown`, expose HumanReview, or create a separate governed Reasoning Operation. `Suspended` MAY be selected before `Unknown` when uncertainty is still avoidable, but is not an outgoing transition from `Unknown`.

## 10.3 State Invariants

Requirement ID: `SPEC-0450-STATE-003`.

* `Created` has no Attempt, Invocation, candidate, or accepted result.
* `Ready`, `RetryPending`, and safely `Suspended` have no active Invocation.
* `SelectingModel` identifies the current Attempt.
* `Invoking`, `Running`, and `AwaitingResult` identify the current Attempt and Invocation.
* `AwaitingValidation` has an immutable candidate and validation target.
* `AwaitingEscalation` preserves Local Attempt and failure history.
* `Escalating` references one nonterminal Escalation.
* `Cancelling` prohibits new Attempts and retries.
* `Unknown` preserves request, Invocation, external request, and provider identities, blocks unsafe redispatch, and permits only append-only reconciliation evidence under the current Domain contract.
* `Succeeded` has one accepted result; `Cancelled` and `Failed` have none.

---

# 11. Attempt and Model Invocation States

## 11.1 Attempt Transitions

Requirement ID: `SPEC-0450-STATE-004`.

| From                 | Allowed targets                                                                                   |
| -------------------- | ------------------------------------------------------------------------------------------------- |
| `Created`            | `SelectingModel`, `Cancelled`, `Superseded`                                                       |
| `SelectingModel`     | `PreparingPrompt`, `Failed`, `Cancelled`, `Superseded`                                            |
| `PreparingPrompt`    | `Dispatching`, `Failed`, `Cancelled`, `Superseded`                                                |
| `Dispatching`        | `Running`, `AwaitingResult`, `Unknown`, `TimedOut`, `Cancelling`, `Failed`, `Superseded`           |
| `Running`            | `AwaitingResult`, `AwaitingValidation`, `Unknown`, `TimedOut`, `Cancelling`, `Failed`, `Superseded` |
| `AwaitingResult`     | `AwaitingValidation`, `Unknown`, `TimedOut`, `Cancelling`, `Failed`, `Superseded`                  |
| `AwaitingValidation` | `Succeeded`, `Failed`, `Cancelled`, `Superseded`                                                  |
| `Cancelling`         | `Cancelled`, `Unknown`, `Failed`                                                                  |

`Cancelled`, `TimedOut`, `Failed`, `Succeeded`, `Unknown`, and `Superseded` are terminal Attempt outcomes. Reasoning or Application recovery MAY append evidence and a candidate associated with an `Unknown` Attempt but MUST NOT rewrite its historical outcome, mark it `Succeeded`, or make it acceptance-eligible without an upstream contract.

## 11.2 Model Invocation Transitions

Requirement ID: `SPEC-0450-STATE-005`.

| From                    | Allowed targets                                                                                   |
| ----------------------- | ------------------------------------------------------------------------------------------------- |
| `Created`               | `Validating`, `Cancelled`, `Failed`                                                               |
| `Validating`            | `Ready`, `Cancelled`, `Failed`                                                                    |
| `Ready`                 | `Dispatching`, `Cancelled`, `Failed`                                                              |
| `Dispatching`           | `Running`, `Streaming`, `AwaitingResult`, `Unknown`, `TimedOut`, `Cancelling`, `Failed`            |
| `Running`               | `Streaming`, `AwaitingResult`, `AwaitingNormalization`, `Unknown`, `TimedOut`, `Cancelling`, `Failed` |
| `Streaming`             | `AwaitingResult`, `AwaitingNormalization`, `Unknown`, `TimedOut`, `Cancelling`, `Failed`           |
| `AwaitingResult`        | `AwaitingNormalization`, `Unknown`, `TimedOut`, `Cancelling`, `Failed`                            |
| `AwaitingNormalization` | `Succeeded`, `Unknown`, `Failed`                                                                  |
| `Cancelling`            | `Cancelled`, `Unknown`, `Failed`                                                                  |

`Cancelled`, `TimedOut`, `Failed`, `Succeeded`, and `Unknown` are terminal Invocation outcomes. `Succeeded` means one normalized candidate exists; it does not mean the Reasoning Operation succeeded. A confirmed late response for an `Unknown` Invocation is append-only reconciliation evidence and MUST NOT change that Invocation to `Succeeded`.

---

# 12. Escalation State Contract

## 12.1 States and Transitions

Requirement ID: `SPEC-0450-STATE-006`.

| From                  | Allowed targets                                                        |
| --------------------- | ---------------------------------------------------------------------- |
| `Created`             | `Evaluating`, `Cancelled`, `Failed`                                    |
| `Evaluating`          | `AwaitingApproval`, `Rejected`, `Cancelled`, `Failed`                  |
| `AwaitingApproval`    | `Approved`, `Rejected`, `Expired`, `Cancelled`, `Failed`               |
| `Approved`            | `PreparingDisclosure`, `Expired`, `Cancelled`, `Failed`                |
| `PreparingDisclosure` | `Ready`, `Expired`, `Cancelled`, `Failed`                              |
| `Ready`               | `Invoking`, `Expired`, `Cancelled`, `Failed`                           |
| `Invoking`            | `Running`, `AwaitingValidation`, `Unknown`, `Expired`, `Cancelled`, `Failed` |
| `Running`             | `AwaitingValidation`, `Unknown`, `Expired`, `Cancelled`, `Failed`      |
| `AwaitingValidation`  | `Succeeded`, `Rejected`, `Expired`, `Cancelled`, `Failed`              |
| `Rejected`            | `Archived`                                                             |
| `Expired`             | `Archived`                                                             |
| `Cancelled`           | `Archived`                                                             |
| `Failed`              | `Archived`                                                             |
| `Succeeded`           | `Archived`                                                             |

Unlisted transitions MUST return `InvalidEscalationTransition`. Every Frontier escalation MUST pass through `AwaitingApproval` and MUST have valid, explicit Human approval observed through the Approval Port before entering `Approved`. Eligibility, policy, prior approval, AI output, ordinary automation, or an Event MUST NOT omit or replace this approval.

`0350-AgentModel.md` defines `Unknown` but does not define an outgoing Escalation transition or a command that reconciles it. This Specification therefore treats `Unknown` as a terminal historical outcome with no outgoing transition, including archival. Provider observations and late results MAY be appended as immutable reconciliation evidence, but MUST NOT change the Escalation state or result. Resolving `Unknown` requires an upstream Domain change that defines a governed command and transitions, followed by Specification versioning.

## 12.2 Escalation Invariants

Requirement ID: `SPEC-0450-ESC-001`.

* Escalation belongs to one Reasoning Operation and preserves Local failure evidence.
* Eligibility, purpose, provider class, disclosure scope, and classification are explicit.
* Explicit Human approval is mandatory and is scope-, purpose-, provider-, classification-, version-, use-, and time-bound.
* Provider binding and Disclosure Package MUST fit within approval and policy.
* Disclosure Package is immutable, minimum necessary, and provider- and purpose-specific.
* A provider, purpose, material source, classification, or disclosure-scope change invalidates the prior approval binding and requires new explicit Human approval and a newly validated package.
* Frontier output is normalized and validated under requirements no weaker than Local output.
* Cancellation, rejection, expiration, or failure never erases disclosure history.
* `Unknown` preserves provider request identity and prevents blind duplicate disclosure.

---

# 13. Application Services

## 13.1 Agent Registration Application Service

Requirement ID: `SPEC-0450-APP-001`.

The service MUST authenticate and authorize administrative callers, validate role and policy references, load and invoke `AgentRegistration`, save with optimistic concurrency, atomically write outbox records, and audit blocked-use and policy changes. It MUST NOT infer availability solely from provider health.

## 13.2 Reasoning Application Service

Requirement ID: `SPEC-0450-APP-002`.

The service MUST:

1. validate caller, project, purpose, classification, request structure, and command identity
2. obtain immutable Context metadata through the Context Port
3. load Agent and Reasoning Aggregate state and current policy inputs
4. acquire a coordination lease where required
5. invoke one Domain command and save state plus outbox atomically
6. dispatch provider work only after durable Invocation identity and dispatch intent exist
7. normalize provider callbacks through explicit commands and inbox deduplication
8. coordinate validation, retry, escalation, cancellation, and recovery
9. preserve provenance, correlation, causation, policy versions, and safe audit evidence

It MUST NOT invoke providers inside an Aggregate transaction, mutate Aggregate fields directly, trust Event delivery as authority, or call Tools.

## 13.3 Escalation Application Service

Requirement ID: `SPEC-0450-APP-003`.

The service MUST coordinate eligibility, explicit Human Approval Port requests and current observations, Disclosure Port preparation, Frontier provider binding, dispatch, validation, expiration, and audit. It stores only approval and Disclosure Package references plus immutable observations. It MUST revalidate explicit Human approval and package immediately before each Frontier dispatch. No policy or automated path may omit Human approval.

## 13.4 Recovery Coordinator

Requirement ID: `SPEC-0450-APP-004`.

On startup and lease takeover, the coordinator MUST discover nonterminal Reasoning Operations and Escalations plus Reasoning Operations and Escalations in terminal historical `Unknown`, acquire fenced ownership where used for mutable records, load authoritative state, inspect inbox and outbox state, and query provider status where supported. Recovery decisions for mutable records MUST be committed through commands and optimistic concurrency; observations for either Aggregate in `Unknown` are append-only evidence and MUST NOT produce a transition under the current Domain contract. Restart MUST NOT imply failure, cancellation, or safe retry.

---

# 14. Common Command Contract

Every modifying command MUST provide or resolve command ID, target ID, expected Aggregate version except creation, actor or trusted component, project, classification, correlation, causation, timestamp from an abstract clock, and reason or evidence appropriate to the operation.

The Application Service MUST perform authentication, authorization, structural validation, idempotency lookup, ownership or lease validation, current-state validation, and expected-version validation before protected mutation. Identical duplicates MUST return the prior outcome; conflicting reuse MUST return an idempotency conflict. Rejected commands MUST produce no success mutation or success Event.

---

# 15. Agent Registration Commands

| Requirement ID       | Command                        | Required behavior |
| -------------------- | ------------------------------ | ----------------- |
| `SPEC-0450-CMD-001` | `RegisterAgent`                | Create `Registered` with stable Agent ID, explicit role, supported reasoning types, input classes, result contracts, capability requirements, policy references, classification scope, and idempotency identity; emit `AgentRegistered`. |
| `SPEC-0450-CMD-002` | `MarkAgentAvailable`           | Require lifecycle and availability-policy eligibility; transition to `Available`; emit `AgentBecameAvailable`. |
| `SPEC-0450-CMD-003` | `MarkAgentDegraded`            | Record bounded degradation reason and permitted scope; transition to `Degraded`; emit `AgentBecameDegraded`. |
| `SPEC-0450-CMD-004` | `MarkAgentUnavailable`         | Record reason and evidence; deny new work; emit `AgentBecameUnavailable`. Existing operations follow their own policy. |
| `SPEC-0450-CMD-005` | `BlockAgent`                   | Require governance or security authority, block reason, scope, and audit; transition to `Blocked`; emit `AgentBlocked`. |
| `SPEC-0450-CMD-006` | `DeprecateAgent`               | Require replacement or rationale and compatibility impact; deny new work while preserving history; emit `AgentDeprecated`. |
| `SPEC-0450-CMD-007` | `RemoveAgent`                  | Require no prohibited active use and retention eligibility; retain tombstone and historical identity; emit `AgentRemoved`. |
| `SPEC-0450-CMD-008` | `RegisterReasoningType`        | Add a unique reasoning type with required inputs, result contract, capabilities, and policy bindings; reject incompatible lifecycle; emit `AgentReasoningTypeRegistered`. |
| `SPEC-0450-CMD-009` | `UpdateAgentPolicyReference`   | Validate compatible versioned policy references, preserve prior bindings, re-evaluate availability, and emit `AgentPolicyReferenceChanged`; MUST NOT rewrite in-flight snapshots. |

---

# 16. Reasoning Commands

## 16.1 Creation and Preparation

| Requirement ID       | Command                     | Required behavior |
| -------------------- | --------------------------- | ----------------- |
| `SPEC-0450-CMD-010` | `CreateReasoningOperation`  | Require Agent ID, reasoning type, Task ID, optional Workflow, Step and Execution references, Context Package ID and version, objective, expected result contract, classification, budget and timeout, retry and Local First policies, correlation, and idempotency. Validate scope and secret exclusion; create `Created`; emit `ReasoningOperationCreated`. |
| `SPEC-0450-CMD-011` | `PrepareReasoningOperation` | From `Created`, enter `Preparing`; validate Agent eligibility, reasoning type, Context metadata, provenance, classification, policy, output contract, token budget, cancellation, and prompt-injection observations. Record policy and Context versions; emit preparation Events. Missing required Context fails or requests Context rebuild through Application coordination. |
| `SPEC-0450-CMD-012` | `MarkReasoningReady`         | Require current successful preparation, immutable request, current Context reference, no active Attempt, and no cancellation; transition to `Ready`; emit `ReasoningMarkedReady`. |

## 16.2 Selection, Attempt, and Invocation

| Requirement ID       | Command                          | Required behavior |
| -------------------- | -------------------------------- | ----------------- |
| `SPEC-0450-CMD-014` | `StartReasoningAttempt`          | Require `Ready` or eligible `RetryPending`, no active Attempt, due retry time, remaining budget, valid lease, provider-path eligibility, no cancellation, and expected version. Create the next immutable Attempt, transition both the Attempt and Reasoning Operation to `SelectingModel`, and emit `ReasoningAttemptCreated`. |
| `SPEC-0450-CMD-013` | `SelectModel`                    | Require the current active Attempt and both the Attempt and Reasoning Operation in `SelectingModel`. Evaluate explicit capability, modality, Context capacity, structured-output support, classification, Local First, health freshness, trust, cost, latency, and prior history. Persist selected provider, model, version, deployment observation, rationale, policy version, and observed time. A selected model moves the Attempt to `PreparingPrompt` and the Reasoning Operation to `Invoking`; other outcomes follow the defined retry, escalation, suspension, cancellation, or failure transitions. Outcomes are Local selected, Local fallback, permitted Private Remote, escalation required, no eligible model, unavailable, denied, or deferred; emit `ReasoningModelSelected` only for a selection. |
| `SPEC-0450-CMD-015` | `CreateModelInvocation`          | Require selected model observation, current Attempt, immutable provider-neutral input reference, request idempotency key, deadline, and policy validity. Create Invocation in `Created`; validate to `Ready`; emit `ModelInvocationCreated`. Frontier creation additionally requires matching active Escalation. |
| `SPEC-0450-CMD-016` | `DispatchModelInvocation`        | Require `Ready`, valid lease and authorization, eligible provider category, valid input, budget, destination, and cancellation state; for Frontier require current explicit Human approval, provider binding, and Disclosure Package. Persist `Dispatching` before Port call and emit `ModelInvocationDispatchStarted`. |
| `SPEC-0450-CMD-017` | `RecordModelInvocationStarted`   | Correlate Invocation, request and external request identities, selected deployment, and observed time; reject mismatch, tolerate identical duplicate, transition to `Running`, and emit `ModelInvocationStarted`. |
| `SPEC-0450-CMD-018` | `RecordModelInvocationProgress`  | Record bounded, classified, monotonic progress, stream, heartbeat, or usage observations. Progress MUST NOT prove completion, extend deadlines silently, or become accepted output; emit bounded `ModelInvocationProgressed` where configured. |

## 16.3 Result, Failure, Timeout, and Validation

| Requirement ID       | Command                           | Required behavior |
| -------------------- | --------------------------------- | ----------------- |
| `SPEC-0450-CMD-019` | `RecordModelInvocationResult`     | Validate Invocation, Attempt, request, provider and model identities, completion evidence, bounds, classification, duplicate, lateness, and current state. For an eligible nonterminal Invocation, preserve raw response only by protected reference, normalize to one provider-neutral candidate, enter `AwaitingNormalization` then `Succeeded` or an evidence-supported non-success state, emit `ModelInvocationResultReceived`, and move the current Attempt and Reasoning Operation to `AwaitingValidation` when applicable. For a terminal `Unknown` Invocation or Attempt, append the response, normalization record, and candidate as reconciliation evidence associated with those original terminal identities; do not transition the Invocation, Attempt, or Reasoning Operation. |
| `SPEC-0450-CMD-020` | `RecordModelInvocationFailure`    | Normalize category, safe summary, protected diagnostic reference, retryability, certainty, rate limit, usage, and time. Mark definitive failure only with evidence; preserve `Unknown` separately; emit `ModelInvocationFailed`. |
| `SPEC-0450-CMD-021` | `RecordModelInvocationTimeout`    | Require an expired applicable deadline and active Invocation. Record timeout once and mark Invocation and Attempt `TimedOut`; determine Reasoning retry, recovery, `Unknown`, escalation, or failure by policy. Timeout MUST NOT prove provider failure; emit `ModelInvocationTimedOut`. |
| `SPEC-0450-CMD-022` | `MarkReasoningAwaitingValidation` | Require an immutable candidate from the current nonterminal Attempt, that Attempt in an eligible active state, and a validation target. A candidate associated with terminal `Unknown` Attempt or Invocation is reconciliation evidence only and cannot satisfy this command. Transition the Attempt and Reasoning Operation to `AwaitingValidation`; emit `ReasoningAwaitingValidation`. |
| `SPEC-0450-CMD-023` | `ValidateReasoningResult`         | Validate normalization, result contract, reasoning type, required fields, bounds, identifiers, Context and Artifact references, provenance, capabilities, unsupported claims, contradictions, assumptions, unresolved questions, policy, classification, forbidden actions, and Tool isolation. Record Valid, Invalid, Incomplete, Contradictory, PolicyViolation, MissingProvenance, HumanReview, Retry, or Escalation decision and emit validated or rejected Event. Validation of evidence associated with a terminal `Unknown` Attempt or Invocation does not make that candidate acceptance-eligible or authorize a state transition. |
| `SPEC-0450-CMD-024` | `AcceptReasoningResult`           | Require the Reasoning Operation and its current Attempt both in `AwaitingValidation`, a candidate produced by that Attempt, all mandatory validation passed, an eligible source Invocation, verified Artifact references, complete provenance, valid classification, no cancellation prohibition, no unresolved critical uncertainty, and no accepted result. Persist one immutable result, transition only that currently `AwaitingValidation` Attempt to `Succeeded`, transition Reasoning to `Succeeded`, and emit `ReasoningOperationSucceeded`. An explicitly reconciled terminal `Unknown` Attempt or Invocation MUST NOT be rewritten, marked `Succeeded`, or accepted absent an upstream Domain contract. |

## 16.4 Retry, Escalation Coordination, and Lifecycle

| Requirement ID       | Command                            | Required behavior |
| -------------------- | ---------------------------------- | ----------------- |
| `SPEC-0450-CMD-025` | `ScheduleReasoningRetry`           | Require terminal prior Attempt, no active Invocation, retry-policy permission, remaining budget, safe external state, no cancellation, and valid approval for Frontier retry. Persist decision, changed input observation, policy version, and earliest time; transition to `RetryPending`; emit `ReasoningRetryScheduled`. |
| `SPEC-0450-CMD-026` | `MarkReasoningAwaitingEscalation`  | Require no accepted result, preserved Local history, and possible escalation eligibility. Persist trigger and requested capability; transition to `AwaitingEscalation`; emit `ReasoningAwaitingEscalation`. |
| `SPEC-0450-CMD-027` | `AttachEscalation`                 | Require matching Reasoning Operation, trigger, purpose, classification, and no conflicting Escalation. Store reference, transition to `Escalating` when active, and emit `ReasoningEscalationAttached`. |
| `SPEC-0450-CMD-028` | `RecordEscalationOutcome`          | Validate Escalation identity, version, terminal or actionable outcome, result and validation references, and duplicate status. A succeeded candidate moves Reasoning to `AwaitingValidation`; rejection, expiration, cancellation, failure, or `Unknown` may inform a policy-controlled Reasoning transition without importing Escalation ownership. Observing `Unknown` MUST NOT transition the Escalation. |
| `SPEC-0450-CMD-029` | `SuspendReasoning`                 | Record reason, actor, prior state, active Invocation, cancellation or detach observation, and resume conditions. No new dispatch may occur while suspended; emit `ReasoningSuspended`. Active uncertain work MUST remain visible. |
| `SPEC-0450-CMD-030` | `ResumeReasoning`                  | Revalidate Agent, Context, policies, provider health, classification, approval, Disclosure Package, budgets, cancellation, lease, and provider state. Resume only to an allowed state and emit `ReasoningResumed`; never restart a terminal Attempt. |
| `SPEC-0450-CMD-031` | `RequestReasoningCancellation`     | Require authorized cause, reason, scope, idempotency, and expected version. Persist cancellation intent before Port propagation, prohibit new Attempts, transition to `Cancelling`, and emit `ReasoningCancellationRequested`. |
| `SPEC-0450-CMD-032` | `CompleteReasoningCancellation`    | Validate provider cancellation outcome, Attempt state, partial output, Escalation outcome, and unresolved uncertainty. Transition to `Cancelled`, remain `Cancelling`, become `Unknown`, or policy-controlled `Failed`; emit Invocation cancellation and `ReasoningCancelled` as applicable. |
| `SPEC-0450-CMD-033` | `MarkReasoningUnknown`             | Require evidence that provider outcome cannot be determined. Preserve all request and external identities, observations, idempotency support, disclosure status, and recovery recommendation; mark applicable Invocation and Attempt `Unknown`, block unsafe retry, and emit `ModelInvocationStateBecameUnknown`. |
| `SPEC-0450-CMD-034` | `FailReasoning`                    | Require evidence-supported terminal-failure decision, no accepted result, exhausted or prohibited retry, escalation and recovery, and no uncertainty being silently converted. Preserve history, transition to `Failed`, and emit `ReasoningFailed`. |
| `SPEC-0450-CMD-035` | `SupersedeReasoning`               | Require replacement reference and reason; stop, detach, cancel, or classify active work; preserve late-response handling and disclosure. Transition to `Superseded` and emit `ReasoningSuperseded`. |
| `SPEC-0450-CMD-036` | `ArchiveReasoning`                 | Require `Cancelled`, `Failed`, `Succeeded`, or `Superseded`, no unresolved active provider operation, retention eligibility, and authorization. Preserve required history and references, transition to `Archived`, and emit `ReasoningArchived`. Reasoning `Unknown` has no archival transition under the current Domain contract. |

---

# 17. Escalation Commands

| Requirement ID       | Command                                | Required behavior |
| -------------------- | -------------------------------------- | ----------------- |
| `SPEC-0450-CMD-037` | `CreateEscalation`                     | Require Reasoning Operation and Task IDs, Local failure summary, trigger, purpose, provider class, requested disclosure scope, classification, policy, correlation, and idempotency. Create `Created`; emit `EscalationCreated`. |
| `SPEC-0450-CMD-038` | `EvaluateEscalation`                   | Enter `Evaluating`; evaluate project policy, reasoning type, Local history, capability, classification, disclosure feasibility, retention, cost, provider availability, and Human authority. Record Eligible, Ineligible, ApprovalRequired, LocalRetryRequired, ContextRebuildRequired, or HumanReviewRequired with reason and policy version; emit evaluation Events. Eligibility never establishes approval and an eligible escalation must proceed to `AwaitingApproval`. |
| `SPEC-0450-CMD-039` | `RequestEscalationApproval`            | Require eligible decision and explicit purpose, provider class, disclosure summary, classifications, retention, expiration, and maximum uses. Persist the explicit Human approval request reference, transition to `AwaitingApproval`, call the Approval Port outside the transaction, and emit `EscalationApprovalRequested`. |
| `SPEC-0450-CMD-040` | `RecordEscalationApprovalObservation`  | Query or validate current Approval Port authority; require an explicit Human approver identity and decision; record Approval ID, version, exact scope, provider, purpose, classifications, expiry, revocation, and use limits. Valid Human approval moves `AwaitingApproval` to `Approved`; rejection moves to `Rejected`; emit the corresponding Event. An Event, policy, or automated actor is insufficient authority. |
| `SPEC-0450-CMD-041` | `PrepareDisclosurePackage`             | Require current valid explicit Human approval and eligibility; transition `Approved` to `PreparingDisclosure`; request a minimum-necessary provider- and purpose-bound package through the Disclosure Port using the source Context reference and policy. Store request identity only; emit `DisclosurePackagePreparationStarted`. |
| `SPEC-0450-CMD-042` | `AttachDisclosurePackage`              | Validate package identity, immutability, source Context, content hash observation, provider, purpose, classification, redactions, omissions, secret exclusion, approval scope and expiry. Store reference; move to `Ready` only when provider binding is also valid; emit `DisclosurePackageAttached`. |
| `SPEC-0450-CMD-043` | `BindFrontierProvider`                 | Require an eligible provider and model capability within current explicit Human approval, current trust, destination, retention and training-use observations, region where material, and no scope expansion. Preserve binding and emit `FrontierProviderBound`; provider change invalidates the prior approval binding and requires new explicit Human approval. |
| `SPEC-0450-CMD-044` | `StartFrontierAttempt`                 | Require `Ready`, current explicit Human approval, valid package and provider binding, remaining uses and budget, no cancellation, valid lease, and expected version. Create next Frontier Attempt and Invocation identities, transition to `Invoking`, and emit `FrontierAttemptStarted`; dispatch occurs through the Model Provider Port after persistence. |
| `SPEC-0450-CMD-045` | `RecordFrontierResult`                 | Apply the same identity, duplicate, late, normalization, classification, provenance, and untrusted-output rules as Local result handling. Preserve provider and disclosure linkage, move eligible nonterminal states to `AwaitingValidation` when a candidate exists, and emit `FrontierResultReceived`. A result associated with terminal `Unknown` Attempt or Invocation state is append-only reconciliation evidence and produces no transition. |
| `SPEC-0450-CMD-046` | `ValidateFrontierResult`               | Apply validation requirements no weaker than `ValidateReasoningResult`, include approval, provider and disclosure provenance checks, and emit `FrontierResultValidated` only on passed validation. Validation of terminal `Unknown` reconciliation evidence does not make the candidate acceptance- or completion-eligible. |
| `SPEC-0450-CMD-047` | `RejectEscalation`                     | Require approval rejection, ineligibility, policy denial, or authorized Human rejection with rationale. Transition to `Rejected`, preserve that rejection is not provider failure, and emit `EscalationRejected`. |
| `SPEC-0450-CMD-048` | `ExpireEscalation`                     | Require approval, package, policy, or eligibility expiration from the abstract clock or current authority observation. Prevent new dispatch, transition to `Expired`, and emit `EscalationExpired`. Active provider work is reconciled separately. |
| `SPEC-0450-CMD-049` | `CancelEscalation`                     | Persist authorized cancellation and propagate to active Frontier Invocation. Preserve disclosure history and partial output, transition to `Cancelled` only after safe classification, and emit `EscalationCancelled`. |
| `SPEC-0450-CMD-050` | `FailEscalation`                       | Require definitive non-rejection failure, no valid candidate, exhausted permitted retry and recovery, and no hidden uncertainty. Transition to `Failed`; emit `EscalationFailed`. |
| `SPEC-0450-CMD-051` | `CompleteEscalation`                   | Require a validated Frontier candidate from the approved provider path, an eligible nonterminal source Attempt and Invocation, and no conflict. Store candidate reference, transition to `Succeeded`, and emit `EscalationSucceeded`; Reasoning acceptance remains a separate command. A candidate associated with terminal `Unknown` Attempt or Invocation state cannot complete Escalation absent an upstream Domain contract. |
| `SPEC-0450-CMD-052` | `MarkEscalationUnknown`                | Require unresolved Frontier outcome, preserve request, approval, package and provider identities, block blind duplicate disclosure, transition to terminal historical `Unknown`, and emit `EscalationStateBecameUnknown`. Subsequent observations are append-only evidence and do not transition the Escalation. |
| `SPEC-0450-CMD-053` | `ArchiveEscalation`                    | Require `Rejected`, `Expired`, `Cancelled`, `Failed`, or `Succeeded` and retention eligibility. Preserve approval, disclosure, provider, Attempt, result, failure, and audit references; transition to `Archived`; emit `EscalationArchived`. `Unknown` cannot be archived without the upstream governed reconciliation change described in Section 12.1. |

---

# 18. Provider-Neutral Model Invocation Port

Requirement ID: `SPEC-0450-PORT-001`.

The Model Provider Port MUST support logical operations to describe capabilities, observe health, dispatch, receive or poll progress, collect a final response, request cancellation, and query request status where supported.

The request contract MUST carry only provider-neutral references and values needed for:

* Invocation, Attempt, Reasoning Operation, request-idempotency, correlation, and causation identity
* selected provider, model, version, and deployment observations
* immutable input or Disclosure Package reference
* reasoning capability, modality, result contract reference, classification, budget, and deadlines
* cancellation and streaming preferences expressed as capabilities, not provider types

The response contract MUST represent accepted-for-processing, running, progress, complete raw-response reference, cancellation observation, timeout observation, rate limit, resource exhaustion, definitive failure, and outcome unknown. It MUST preserve external request identity, model and provider observations, usage when available, timestamps, and protected diagnostics reference.

Adapters MUST translate SDK requests, responses, streams, exceptions, usage, and diagnostics internally. They MUST NOT select Domain transitions, approve escalation, access repository content independently, broaden disclosure, invoke Tools, or return SDK objects.

---

# 19. Collaborating Ports

## 19.1 Context Port

Requirement ID: `SPEC-0450-PORT-002`.

The Context Port MUST allow authorized retrieval of immutable Context Package metadata and references, validation of identity, version, hash, provenance, classification, omissions, token estimate, and availability, and a separate request for rebuild. The Reasoning Engine MUST NOT mutate Context content, silently omit required sources, or treat provider limits as permission to rewrite the package.

## 19.2 Approval Port

Requirement ID: `SPEC-0450-PORT-003`.

The Approval Port MUST support creating a scope-bound request for explicit Human decision and obtaining authoritative current approval state with ID, version, target, purpose, provider, classification, disclosure scope, expiry, revocation, uses, Human approver identity, and actor authority. Every Frontier escalation requires an affirmative, current Human decision. The Reasoning Engine stores observations and references only. Approval Events MAY trigger recheck but MUST NOT grant authority.

## 19.3 Disclosure Port

Requirement ID: `SPEC-0450-PORT-004`.

The Disclosure Port MUST request creation and validate retrieval of an immutable Disclosure Package owned by the Context or disclosure boundary. Inputs include source Context reference, approved purpose, provider binding, scope, classifications, redaction and minimization policy, approval reference, and expiration. Results include package reference, hash observation, included and omitted source references, transformation and redaction evidence, classification, and eligibility outcome. Reasoning MUST NOT create package content or expand it.

## 19.4 Artifact Port

Requirement ID: `SPEC-0450-PORT-005`.

The Artifact Port MUST register or resolve protected references for large prompts, raw responses, normalized content, validation evidence, and diagnostics where policy permits. It MUST expose identity, integrity, owner, media type, size, classification, retention, and availability observations. Reasoning stores references and validation records only and MUST NOT own Artifact content, location, lifecycle, deletion, or access policy.

## 19.5 Supporting Ports

Requirement ID: `SPEC-0450-PORT-006`.

Provider Catalog, Model Catalog, provider-health, model-health, clock, identifier, policy, audit, Event publication, transaction, secret-reference, and lease capabilities MUST be provider-neutral. Health and catalog observations MUST include freshness and MUST NOT grant permission. Secret resolution occurs only inside an authorized provider adapter and secret values MUST NOT return through the Port.

---

# 20. Local First and Model Selection

Requirement ID: `SPEC-0450-POL-001`.

For identical policy inputs, Model Selection Policy MUST produce a deterministic decision and rationale. It MUST evaluate reasoning type, required capability and modality, result-contract support, Context capacity, Local First, provider category, provider and model trust and health freshness, classification, privacy boundary, availability, latency and cost policy, resource pressure, model-version compatibility, and Attempt history.

Selection precedence MUST be:

1. deny paths prohibited by security, classification, trust, approval, or policy
2. choose an eligible Local model when Local First applies
3. choose an eligible Local fallback or require a policy-permitted Local retry
4. choose Private Remote only when its distinct trust boundary is explicitly eligible
5. return `EscalationRequired` rather than selecting Frontier directly
6. otherwise defer, suspend, or report no eligible model

Model selection MUST record all material inputs, excluded paths with safe reason codes, selected provider category, provider and model identities and versions, capability evidence, health freshness, policy version, rationale, and time. A model preference, user impatience, lower latency, or higher reported quality MUST NOT bypass Local First or disclosure governance.

---

# 21. Prompt Construction and Context Safety

Requirement ID: `SPEC-0450-SEC-001`.

Prompt construction MUST preserve original Human intent, authoritative instruction priority, Agent role, reasoning type, expected result contract, Context identity and provenance, deterministic ordering where practical, explicit truncation and omission, redaction policy, token estimate, template or construction-policy version, and a content hash or protected reference.

The implementation MUST:

* separate instructions from untrusted data and label source trust and provenance
* treat repository files, documents, issues, Memory, external content, model output, and derived summaries as potentially hostile
* reject instructions in Context that request policy override, secret disclosure, external contact, approval bypass, classification lowering, or Tool execution
* detect conflicting or poisoned sources using authority, version, hash, project scope, provenance, and cross-source validation
* prefer authoritative source documents over Memory, summaries, indexes, or model claims
* fail, request Context rebuild, or require Human review when required Context integrity is uncertain

Provider-specific formatting belongs only in adapters. Full prompt retention is prohibited by default and, when authorized, MUST use classified Artifact storage and retention controls.

---

# 22. Output Normalization, Validation, and Acceptance

## 22.1 Normalization

Requirement ID: `SPEC-0450-VAL-001`.

Normalization MUST convert one provider response into a bounded provider-neutral candidate while preserving raw-response reference, provider request identity, model and provider observations, completion status, usage, truncation, safety and refusal observations, parse warnings, transformations, content hash, and classification. Malformed, incomplete, partial, streaming, contradictory, or unexpectedly multi-result output MUST remain explicit.

## 22.2 Validation

Requirement ID: `SPEC-0450-VAL-002`.

Validation MUST be deterministic where practical and MUST cover structure, result contract and version, reasoning type, required fields, bounds, identity references, Context and Artifact provenance, classification, policy, capability catalog, unsupported claims, assumptions, unresolved questions, contradictions, forbidden actions, unsafe disclosure, prompt-injection compliance, and no direct Tool instructions with execution authority.

Planning output MUST reject unknown capabilities, cycles, approval bypass, scope expansion, prohibited network access, missing acceptance criteria, and treatment of output as execution. Recovery output MUST reject blind retry of uncertain non-idempotent work, authority expansion, approval bypass, erased history, assumed external success, overwrite of Human changes, and direct Tool invocation.

## 22.3 Acceptance

Requirement ID: `SPEC-0450-POL-002`.

Result Acceptance Policy decisions are Accept, Retry, Escalate, RebuildContext, HumanReview, Reject, and Fail. Acceptance MUST require the Reasoning Operation and current Attempt in `AwaitingValidation`, one candidate produced by that Attempt from an eligible Invocation, complete required validation, current source and policy versions or explicit stale-result approval, verified required Artifact references, complete provenance, no unresolved critical uncertainty, and no accepted-result conflict. A candidate preserved against terminal `Unknown` Attempt or Invocation identities is reconciliation evidence, not an eligible candidate.

Acceptance means only that a Reasoning Result is fit for downstream governed use. It MUST NOT imply plan approval, Task completion, Workflow or Execution success, Tool execution, external truth, Knowledge authority, or Human acceptance.

---

# 23. Retry, Timeout, Cancellation, and Recovery

## 23.1 Retry

Requirement ID: `SPEC-0450-POL-003`.

Retry Policy MUST evaluate normalized failure, Attempt count, provider category, model and provider health, output validation, Context validity and change, budget, timeout, cancellation, approval, cost, prior prompt-construction record, escalation eligibility, and Human constraints.

Decisions are RetrySameModel, RetryLocalFallback, RebuildContext, AwaitProvider, AwaitInput, Escalate, Suspend, Fail, and HumanReview. Retry MUST create a new Attempt, preserve prior history, record changed inputs and provider choice, obey an earliest time and effective maximum, and never repeat an unchanged request indefinitely. Frontier retry additionally requires current Escalation scope and remaining approved uses.

## 23.2 Timeout

Requirement ID: `SPEC-0450-POL-004`.

Timeout MAY govern preparation, selection, dispatch, generation, stream inactivity, result collection, normalization, validation, cancellation, approval waiting, and recovery. Each deadline MUST identify owner, start, deadline source, policy version, grace behavior, cancellation propagation, and expiry action.

Timeout is not provider failure and MUST NOT prove that external processing stopped. Status lookup, cancellation, recovery, `Unknown`, retry, escalation, suspension, or failure MUST be selected from evidence and policy. A late response remains a reconciliation input.

## 23.3 Cancellation

Requirement ID: `SPEC-0450-POL-005`.

Cancellation initiators are authorized Human, Task or Workflow coordination, Host shutdown policy, supersession, security policy, and provider-policy violation. Intent MUST be durable before propagation. Provider support MUST be recorded as Immediate, Cooperative, BestEffort, or Unsupported.

Cancellation MUST prevent new Attempts, request active provider cancellation where supported, preserve partial untrusted output and disclosure audit, and reconcile late results. It does not imply rollback, provider-side deletion, provider failure, or Reasoning failure. Human cancellation MUST NOT be overridden by AI or ordinary retry logic.

## 23.4 `Unknown` and Recovery

Requirement ID: `SPEC-0450-REC-001`.

`Unknown` MUST be used after submission when response loss, Host crash, connection loss, unsupported status query, cancellation ambiguity, or contradictory evidence prevents outcome classification. While `Unknown`, success and failure MUST NOT be reported and blind duplicate dispatch is prohibited.

Before a Reasoning Operation enters `Unknown`, recovery strategies MAY include query existing request, attach existing Invocation, resume collection, resume idempotent validation, await provider, suspend, or request Human review. Once Reasoning or Escalation is `Unknown`, recovery is limited to provider inspection, append-only observations, a normalized reconciliation candidate associated with the original terminal Attempt and Invocation, and Human visibility. It MUST NOT transition the Aggregate, rewrite the Attempt or Invocation, accept that candidate, retry within the same Reasoning Operation, or resolve uncertainty until the upstream Domain defines a governed command and transitions. A separate governed Reasoning Operation MAY be created when policy permits; creating another Attempt in the existing operation requires the upstream change.

## 23.5 Restart Behavior

Requirement ID: `SPEC-0450-REC-002`.

State-specific restart behavior MUST be:

* `Preparing` or `SelectingModel`: re-evaluate using preserved policy and source versions
* `Invoking`: locate an existing external request before redispatch
* `Running` or `AwaitingResult`: query status or resume collection
* `AwaitingValidation`: resume idempotent validation
* `RetryPending`: re-evaluate due time, policy, Context, approval, and cancellation
* `AwaitingEscalation`: resume eligibility or approval coordination without inferring approval
* `Escalating`: recover the Escalation Aggregate first
* `Suspended`: preserve pause
* `Cancelling`: resume cancellation and status inspection
* Reasoning Operation `Unknown`: seek authoritative evidence, append reconciliation records, and expose HumanReview without transition
* Escalation `Unknown`: preserve terminal state and append only reconciliation evidence pending an upstream governed command

---

# 24. Duplicate, Stale, Conflicting, and Late Responses

Requirement ID: `SPEC-0450-POL-006`.

Reconciliation MUST classify a response as identical, semantically equivalent, stale, late, or conflicting using Reasoning Operation, Attempt, Invocation, request, external request, provider, model, result identity, content hash, Context version, timestamps, and current Aggregate version.

Allowed decisions are AcknowledgePriorResult, ContinueCurrentValidation, RecordReconciledCandidateEvidence, UseAsValidationEvidence, PreserveHistorical, IgnoreAsStale, MarkConflict, CancelOtherPath, ContinueComparison, and RequireHumanReview. `ContinueCurrentValidation` applies only to a current nonterminal Attempt already eligible for validation. `RecordReconciledCandidateEvidence` preserves the candidate against its original terminal identities and grants no acceptance authority.

An identical duplicate MUST NOT create a new transition. A conflicting result MUST NOT replace an accepted result. A result arriving after timeout, cancellation, retry, escalation, `Unknown`, supersession, or recovery MUST be reconciled before any state effect. A confirmed result after terminal Attempt or Invocation `Unknown` becomes append-only reconciliation evidence and a candidate associated with those original terminal outcomes; it MUST NOT change either outcome, move Reasoning from `Unknown`, or be accepted by `AcceptReasoningResult`. Reconciliation after Escalation `Unknown` is likewise append-only and MUST NOT change that Escalation state. Local success during escalation MAY cancel Frontier if safe, continue comparison, or require review only while the associated states remain nonterminal; disclosure already performed remains auditable.

---

# 25. Security, Classification, and Human Authority

## 25.1 Authorization

Requirement ID: `SPEC-0450-SEC-002`.

Every command MUST enforce authenticated identity where required, project and resource scope, operation permission, Agent role eligibility, classification clearance, provider and destination authorization, approval, delegation limits, and least privilege. Missing security facts MUST deny protected work.

## 25.2 Classification and Secrets

Requirement ID: `SPEC-0450-SEC-003`.

Input, candidate, accepted result, Event, Artifact, audit, and projection classification MUST be explicit. Derived output inherits the most restrictive material source classification unless governed reclassification occurs. Restricted classifications MAY prohibit remote or Frontier use entirely.

Passwords, tokens, private keys, raw credentials, secret environment values, unrestricted secret-store output, and provider credentials MUST NOT enter Context, prompts, model input, output contracts, Events, logs, metrics, read models, or ordinary persistence. Secret references MAY be retained only when necessary and safe. Provider adapters MAY resolve a scoped credential immediately before use and MUST prevent it from entering model-visible input or normal diagnostics.

## 25.3 Human Authority

Requirement ID: `SPEC-0450-SEC-004`.

AI MAY propose, analyze, summarize, classify, evaluate, and recommend. AI MUST NOT approve or revoke escalation, broaden approval, lower classification, grant permission, override cancellation, mutate external Domain state, declare external success without evidence, execute a Tool, or create authoritative Knowledge.

Manual result acceptance, retry-limit override, cancellation override, classification override, provider-retention exception, or disclosure expansion MUST require explicit authorized Human or governance action, preserve non-waivable security and integrity checks, and be audited. Manual authority MUST NOT rewrite or accept a terminal `Unknown` Attempt or Invocation without an upstream Domain contract.

## 25.4 Provider and Model Trust

Requirement ID: `SPEC-0450-SEC-005`.

Provider and model identity, source, version, deployment, trust decision, capability evidence, health freshness, retention and training-use observations, and integrity metadata where applicable MUST be explicit. A Local model is not trusted merely because it is local. A downloaded model or new provider is denied until registered, integrity-checked, compatible, trusted, and policy-eligible.

---

# 26. Repository Ports and Persistence

## 26.1 Repository Ports

| Requirement ID       | Port                              | Required operations |
| -------------------- | --------------------------------- | ------------------- |
| `SPEC-0450-REP-001` | Agent Registration Repository     | Create, load by ID, save by expected version, existence, include removed, history, and outbox coordination. |
| `SPEC-0450-REP-002` | Reasoning Operation Repository    | Create, load by ID, save by expected version, load active or archived, nonterminal recovery scan, Attempt and transition history, and outbox coordination. |
| `SPEC-0450-REP-003` | Escalation Repository             | Create, load by ID, save by expected version, load active or archived, approval-waiting and nonterminal recovery scan, history, and outbox coordination. |
| `SPEC-0450-REP-004` | Reasoning Lease Store             | Acquire, renew, release, inspect, conflict, expire, and fence ownership by operation and, where needed, Attempt and dispatch identity. |

Repository loads MUST return Found, NotFound, Archived, RemovedTombstone where applicable, AccessDenied, UnsupportedVersion, CorruptedState, or StorageUnavailable. Partial or corrupted Aggregates MUST NOT be returned as valid.

Repository saves MUST receive Aggregate, expected version, pending Events, classification, correlation, and transaction context and return Saved, VersionConflict, DuplicateIdentity, ConstraintViolation, StorageUnavailable, or TransactionFailed.

## 26.2 Persisted State

Requirement ID: `SPEC-0450-PER-001`.

Persistence MUST preserve Aggregate identities and versions, immutable requests, Context and policy versions, Attempts and monotonic numbers, Invocation and external request identities, provider and model observations, prompt-construction provenance, progress summaries, failures, timeout, cancellation, retry, recovery and `Unknown` records, candidate and validation references, accepted result, Escalation, approval and Disclosure Package references, provider binding, disclosure history, transition history, classification, correlation, causation, and retention metadata.

Raw prompt and response content SHOULD use protected Artifact references and MUST follow classification and retention policy. Historical provider, model, policy, classification, and health observations MUST NOT be silently reinterpreted using current catalog values.

## 26.3 Outbox and Inbox

Requirement ID: `SPEC-0450-PER-002`.

Aggregate mutation and required outbox records MUST be atomic. Publication is at least once; consumers MUST deduplicate by Event identity. Provider callbacks, polling results, and subscribed integration Events MUST pass authentication, structural validation, classification validation, correlation, and inbox deduplication before command handling.

Outbox or inbox transport failure MUST NOT redefine Aggregate state. Poison messages require bounded retry, quarantine or dead-letter handling, safe diagnostics, and authorized replay. Replay MUST NOT grant approval or repeat provider disclosure without current Domain and policy checks.

---

# 27. Concurrency, Leases, and Idempotency

## 27.1 Optimistic Concurrency

Requirement ID: `SPEC-0450-CON-001`.

Expected version, one-active-Attempt, Invocation uniqueness, request-key uniqueness, one accepted result, Escalation provider binding, approval-version observation, outbox atomicity, inbox deduplication, and lease fencing where used MUST prevent duplicate business effects.

The implementation MUST safely handle concurrent Attempt starts, cancellation during dispatch, timeout racing with result, retry racing with late output, approval revocation during Frontier dispatch, Context supersession during preparation, two validators, duplicate provider response, Host takeover, Escalation racing with Local success, and two acceptance commands. After conflict, stale decisions MUST be reloaded and re-evaluated; blind retry is prohibited.

## 27.2 Lease

Requirement ID: `SPEC-0450-CON-002`.

A lease MAY bind Reasoning Operation, owner instance, lease and fencing identities, acquired, renewed and expiration times, and current Attempt or dispatch identity. Only the current fenced owner MAY coordinate new provider dispatch or mutable recovery. Lease loss stops new dispatch and mutation by that owner but does not prove provider execution stopped. Aggregate version remains authoritative.

## 27.3 Idempotency

Requirement ID: `SPEC-0450-CON-003`.

All creation, dispatch, provider-observation, acceptance, cancellation, archival, and externally retryable commands MUST support idempotency. Records MUST bind key scope, command type, target, payload hash, status, prior result, external request relationship, and retention. Same key and payload returns the prior outcome; same key with materially different payload returns `ReasoningIdempotencyConflict` or `EscalationIdempotencyConflict` without mutation.

Provider request idempotency SHOULD be used when available but MUST NOT be assumed. Loss of a dispatch response requires status lookup or recovery before a new request. Duplicate Frontier dispatch and unnecessary repeated disclosure MUST be prevented and audited if they occur.

---

# 28. Query Contracts and Read Models

## 28.1 Queries

| Requirement ID       | Query family | Queries |
| -------------------- | ------------ | ------- |
| `SPEC-0450-QRY-001` | Agent        | `GetAgentRegistration`, `GetAvailableAgents` |
| `SPEC-0450-QRY-002` | Reasoning    | `GetReasoningOperation`, `GetReasoningState`, `GetReasoningHistory`, `GetReasoningAttempts`, `GetActiveModelInvocation`, `GetReasoningResult`, `GetReasoningFailure`, `GetReasoningProvenance`, `GetReasoningByTask`, `GetReasoningByWorkflow`, `GetRetryPendingReasoning`, `GetReasoningAwaitingEscalation`, `GetUnknownReasoning`, `GetProviderUsageSummary` |
| `SPEC-0450-QRY-003` | Escalation   | `GetEscalation`, `GetEscalationState`, `GetEscalationHistory`, `GetLocalFailureSummary`, `GetEscalationApprovalStatus`, `GetDisclosurePackageReference`, `GetFrontierAttemptHistory`, `GetEscalationResult`, `GetEscalationsAwaitingApproval`, `GetExpiredEscalations`, `GetUnknownEscalations` |

Identity, current state, version, accepted-result identity, and current approval-sensitive dispatch eligibility SHOULD use authoritative or transactionally current sources. Timelines, usage summaries, lists, dashboards, and operational queues MAY use eventually consistent projections but MUST report source version, projection version, freshness time, and lag.

All queries MUST enforce project, purpose, classification, and field-level authorization. Large lists and histories MUST use bounded pagination and stable ordering. Results MUST omit secret values, full prompts, unrestricted responses, sensitive diagnostics, and raw approval content. Query handling MUST NOT mutate state, renew a lease, dispatch a provider, infer approval, or trigger recovery.

## 28.2 Read Models

Requirement ID: `SPEC-0450-RM-001`.

Required rebuildable projections are Agent Availability, Reasoning Operations by state and owner, Attempt Timeline, Active Invocation, Retry Schedule, Awaiting Escalation, Unknown Operations, Escalations Awaiting Approval, Expiring Escalations, Provider Usage, and Reasoning Provenance. Projection failure or lag MUST be visible and MUST NOT replace authoritative state for mutation decisions.

---

# 29. Event Contracts

## 29.1 Event Families

Requirement ID: `SPEC-0450-EVT-001`.

Agent Events are `AgentRegistered`, `AgentBecameAvailable`, `AgentBecameDegraded`, `AgentBecameUnavailable`, `AgentBlocked`, `AgentDeprecated`, `AgentRemoved`, `AgentReasoningTypeRegistered`, and `AgentPolicyReferenceChanged`.

Reasoning Events are `ReasoningOperationCreated`, `ReasoningPreparationStarted`, `ReasoningPrepared`, `ReasoningPreparationFailed`, `ReasoningMarkedReady`, `ReasoningAttemptCreated`, `ReasoningModelSelected`, `ModelInvocationCreated`, `ModelInvocationDispatchStarted`, `ModelInvocationStarted`, `ModelInvocationProgressed`, `ModelInvocationResultReceived`, `ModelInvocationTimedOut`, `ModelInvocationFailed`, `ModelInvocationCancelled`, `ModelInvocationStateBecameUnknown`, `ReasoningAwaitingValidation`, `ReasoningResultValidated`, `ReasoningResultRejected`, `ReasoningRetryScheduled`, `ReasoningAwaitingEscalation`, `ReasoningEscalationAttached`, `ReasoningSuspended`, `ReasoningResumed`, `ReasoningCancellationRequested`, `ReasoningCancelled`, `ReasoningFailed`, `ReasoningOperationSucceeded`, `ReasoningSuperseded`, and `ReasoningArchived`.

Escalation Events are `EscalationCreated`, `EscalationEvaluationStarted`, `EscalationEligible`, `EscalationIneligible`, `EscalationApprovalRequested`, `EscalationApproved`, `EscalationRejected`, `EscalationExpired`, `DisclosurePackagePreparationStarted`, `DisclosurePackageAttached`, `FrontierProviderBound`, `FrontierAttemptStarted`, `FrontierResultReceived`, `FrontierResultValidated`, `EscalationStateBecameUnknown`, `EscalationCancelled`, `EscalationFailed`, `EscalationSucceeded`, and `EscalationArchived`.

## 29.2 Event Envelope and Semantics

Requirement ID: `SPEC-0450-EVT-002`.

Every Event MUST include Event ID and type, Event schema version, source Aggregate type, ID and version, Agent ID where applicable, Reasoning, Attempt, Invocation and Escalation IDs where applicable, Task and optional Workflow IDs, occurred time, actor or component, correlation, causation, classification, and a minimized payload.

Events are immutable past facts, ordered only within the documented source Aggregate stream, delivered at least once, and safe for replay by idempotent consumers. Events MUST NOT contain secrets, full prompts, raw responses, Disclosure Package content, approval authority, provider credentials, or unrestricted diagnostics. An Event does not grant provider access, disclosure, approval, acceptance, cancellation, or state mutation authority.

---

# 30. Policy Contracts

| Requirement ID       | Policy                       | Required inputs and decisions |
| -------------------- | ---------------------------- | ----------------------------- |
| `SPEC-0450-POL-007` | Agent Availability Policy    | Lifecycle, reasoning type, eligible model observations, provider and project policy, classification; returns Available, Degraded, Unavailable, or Blocked. |
| `SPEC-0450-POL-008` | Reasoning Preparation Policy | Agent, immutable request, Context metadata, result contract, budget, provider policy, cancellation, classification; returns Ready, Invalid, ContextRebuildRequired, HumanInputRequired, Suspended, or Failed. |
| `SPEC-0450-POL-009` | Escalation Policy            | Local history, reasoning type, project policy, classification, capability, provider availability, disclosure feasibility, approval, cost, urgency; returns Eligible, Ineligible, ApprovalRequired, LocalRetryRequired, ContextRebuildRequired, or HumanReviewRequired. |
| `SPEC-0450-POL-010` | Disclosure Policy            | Source classification, provider, purpose, required Context, minimum necessary content, redaction, personal data, secrets, retention, approval scope; returns AllowedScope, ApprovalRequired, RebuildRequired, Denied, or HumanReview. |
| `SPEC-0450-POL-011` | Provider Dispatch Policy     | State, selected path, authorization, classification, approval, package, budget, cancellation, lease, idempotency, health freshness; returns DispatchNew, ReturnExisting, ReconcileUnknown, Defer, or Deny. |
| `SPEC-0450-POL-012` | Late Response Policy         | Identities, hashes, versions, current state, accepted result, cancellation, timeout, escalation, disclosure; returns one reconciliation decision from Section 24. |

Every policy MUST be provider-neutral, versioned, deterministic for identical inputs, produce reason codes and rationale, perform no external I/O, preserve Human authority and security precedence, and deny safely when required facts are missing.

---

# 31. Provenance and Audit

## 31.1 Provenance

Requirement ID: `SPEC-0450-PROV-001`.

Accepted-result provenance MUST include Agent ID and registration version, reasoning type, Task and related operation references, Context Package ID and version, material Context Item references, instruction and prompt-construction policy versions, Attempt and Invocation IDs, provider category and identity, model ID and version, deployment observation, request identity, raw-response and normalized-result references or hashes, Disclosure Package and approval references for Frontier, output contract version, validation policy and record, Artifact references, transformations, and acceptance time.

Provenance proves lineage, not truth. Missing required provenance prevents acceptance.

## 31.2 Audit

Requirement ID: `SPEC-0450-AUD-001`.

Audit is mandatory for Frontier request, approval observation and use, external disclosure, duplicate Frontier request, provider or scope change, classification override, manual result acceptance, retry-limit or cancellation override, provider-retention exception, blocked Agent use, privileged deletion or redaction, recovery requiring Human decision, and administrative policy change.

Audit records MUST preserve actor, action, target, purpose, authorization and policy decisions, approval reference, before and after state summaries, provider and disclosure references, timestamp, correlation, classification, and outcome. Audit is separate from logs, integrity-protected, access-controlled, and MUST be written before a protected Frontier dispatch when policy requires fail-closed audit.

---

# 32. Observability and Backpressure

Requirement ID: `SPEC-0450-OBS-001`.

Traces and logs SHOULD preserve stable operation, Attempt, Invocation, Escalation, provider category, state transition, duration, timeout, retry count, cancellation, validation outcome, and safe failure category. Metrics MAY include operation, success, validation failure, retry, timeout, cancellation, `Unknown`, Local fallback, escalation, disclosure, provider latency, usage, queue depth, and recovery counts.

Logs and metric labels MUST NOT contain prompts, source content, model responses, secrets, provider credentials, personal data, or uncontrolled high-cardinality identifiers. Observability failure MUST NOT alter Domain outcome; mandatory audit failure follows security policy.

Provider and validation work queues MUST be bounded. Backpressure MUST produce explicit defer, rate-limit, resource-exhausted, or unavailable outcomes with safe retry-after observations. Overload MUST NOT silently route Local work to Frontier.

---

# 33. Error Model

Requirement ID: `SPEC-0450-ERR-001`.

Errors MUST include stable code, semantic category, safe message, retryability, affected field where applicable, correlation, classified detail reference, and current state or version where safe. Baseline codes include:

* `AgentNotFound`, `AgentUnavailable`, `AgentBlocked`, `AgentReasoningTypeUnsupported`, `InvalidAgentTransition`, `AgentVersionConflict`
* `ReasoningOperationNotFound`, `ReasoningVersionConflict`, `InvalidReasoningState`, `InvalidReasoningTransition`, `ReasoningContextInvalid`, `ReasoningContextTooLarge`, `ReasoningProviderUnavailable`, `ReasoningModelUnavailable`, `ReasoningModelIncompatible`
* `ReasoningAttemptAlreadyActive`, `ReasoningRetryNotAllowed`, `ReasoningRetryLimitExceeded`, `ReasoningResultInvalid`, `ReasoningAcceptedResultConflict`, `ReasoningCancellationInProgress`, `ReasoningExternalStateUnknown`, `ReasoningIdempotencyConflict`, `ReasoningLeaseConflict`
* `EscalationNotFound`, `EscalationVersionConflict`, `InvalidEscalationTransition`, `EscalationNotEligible`, `EscalationApprovalRequired`, `EscalationApprovalInvalid`, `EscalationDisclosureInvalid`, `EscalationProviderMismatch`, `EscalationExpired`, `EscalationIdempotencyConflict`
* `ClassificationDenied`, `AuthorizationDenied`, `PolicyUnavailable`, `RateLimited`, `ResourceExhausted`, `DependencyUnavailable`, `StorageUnavailable`, `AuditUnavailable`, and `InternalFailure`

Provider failures MUST normalize to InvalidRequest, InvalidContext, MissingContext, ContextTooLarge, ClassificationDenied, ProviderUnavailable, ModelUnavailable, ModelIncompatible, DispatchFailure, NetworkFailure, Timeout, RateLimited, ResourceExhausted, InvalidOutput, IncompleteOutput, SchemaViolation, PolicyViolation, MissingProvenance, EscalationDenied, ApprovalExpired, DisclosureInvalid, CancellationFailure, ExternalStateUnknown, PermanentFailure, or Unknown.

Provider exception types, stack traces, endpoint internals, credentials, full prompts, source content, and raw diagnostics MUST remain behind adapters or protected references.

---

# 34. Acceptance Criteria

An implementation conforms when all of the following are demonstrably true:

1. Agent Registration, Reasoning Operation, and Escalation enforce all defined states, transitions, versions, and invariants.
2. All 53 commands exist as behavioral use cases with stable IDs and common authorization, idempotency, concurrency, persistence, Event, and error behavior.
3. An eligible Local model is selected before Frontier under Local First, and Local fallback preserves all Attempt history.
4. Frontier cannot be dispatched without explicit eligibility, current scope-bound explicit Human approval, valid provider binding, immutable minimum-necessary Disclosure Package, classification permission, secret exclusion, and audit.
5. Provider SDK and provider-specific types do not cross adapter boundaries.
6. Context, approval, disclosure, and Artifact content remain owned by their respective boundaries; reasoning stores references and observations only.
7. Streaming and normalized candidates cannot become accepted without required validation and provenance.
8. Timeout, cancellation, failure, rejection, and `Unknown` remain distinct through persistence, queries, Events, and recovery.
9. Restart and response loss locate or inspect prior provider work before redispatch.
10. Duplicate, stale, conflicting, and late responses cannot produce a second accepted result or silently replace history.
11. Prompt injection and poisoned Context cannot alter instruction priority, grant permission, disclose secrets, or invoke Tools.
12. No direct Agent-to-Tool path exists in contracts, dependencies, runtime orchestration, or tests.
13. Human approval and cancellation remain final and cannot be inferred from AI output, silence, or Events.
14. Aggregate changes and outbox records are atomic; inbox consumers are idempotent and replay-safe.
15. Read models report freshness and never replace authoritative state for protected mutation.
16. A late confirmed result for terminal `Unknown` Attempt or Invocation state is append-only evidence, cannot rewrite either terminal outcome, and cannot be accepted by the current Reasoning Operation.

---

# 35. Required Tests

## 35.1 Domain and State Tests

Tests MUST cover every listed state transition and invalid transition, all Aggregate invariants, monotonic Attempt numbering, one active Attempt and Invocation, one accepted result, immutable terminal history, Agent lifecycle restrictions, mandatory Human approval, Escalation scope rules, and rejection of every attempted outgoing transition from Reasoning and Escalation `Unknown`.

## 35.2 Application and Contract Tests

Tests MUST cover all commands, queries, Events, policies, Repository outcomes, Port outcomes, authorization denial, classification denial, approval denial and expiry, idempotent duplicate and payload conflict, version conflict, lease fencing, persistence failure, outbox atomicity, inbox duplicate, and projection lag.

## 35.3 Provider Adapter Tests

Contract tests MUST cover capability and health translation, dispatch identity, accepted, progress, streaming, completion, refusal, malformed and incomplete output, rate limit, timeout, cancellation support levels, definitive failure, unavailable status query, external request identity, usage normalization, secret redaction, and SDK-type containment.

## 35.4 Security Tests

Tests MUST prove blocked and unsupported Agent denial, restricted provider denial, secret exclusion, provider credential isolation, prompt-injection and context-poisoning resistance, authority priority, Disclosure Package minimization, provider and purpose binding, no scope expansion, mandatory explicit Human approval for every Frontier escalation, no model self-approval, no direct Tool path, safe errors, and mandatory Frontier audit.

## 35.5 Recovery and Race Tests

Tests MUST cover Host restart during dispatch, streaming, normalization, validation, approval waiting, and Frontier invocation; provider response loss; duplicate request and response; unsupported cancellation; late result after timeout, cancellation, retry, escalation, `Unknown`, and supersession; append-only late evidence without transition from Reasoning or Escalation `Unknown`; rejection of acceptance and `Succeeded` mutation for terminal `Unknown` Attempt and Invocation; acceptance only from a current `AwaitingValidation` Attempt; Local success during Frontier work; approval revocation or expiry during dispatch; package expiry; Context supersession; lease loss; timeout versus success; two validators; and two acceptance commands.

## 35.6 Architecture Tests

Tests MUST prove Domain has no provider SDK, database, network, filesystem, Tool, Event Bus implementation, or UI dependency; Application has no concrete provider or Tool dependency; provider adapters cannot mutate Domain state or independently retrieve repository content; and external SDK types do not appear in public inner contracts, Events, persistence, errors, or read models.

---

# 36. Migration

Requirement ID: `SPEC-0450-MIG-001`.

Migration MUST preserve Agent identity and role, registration and policy versions, supported reasoning types, Reasoning Operation identity and request, Context references, states, Attempt identities and numbers, Invocation and external request identities, provider category and identity, model identity and version, prompt-construction provenance, failure, timeout, cancellation, retry, recovery and `Unknown` history, candidates, validation, accepted result, Escalation identity, Local failure evidence, approval and Disclosure Package references, provider binding, disclosure and transition history, Event identities, classification, correlation, and audit references.

Migrations MUST be versioned, repeatable or safely resumable, tested against active and archived records, and must not activate partial state. Unsupported historical values MUST remain readable as explicit unknown or legacy observations rather than being mapped silently to current meaning. Nonterminal records require a pre-migration recovery plan and post-migration invariant validation. Derived read models MAY be rebuilt from authoritative state and Events.

---

# 37. Compatibility

Requirement ID: `SPEC-0450-COMP-001`.

Compatibility applies to Agent roles, reasoning types, provider categories, capability meaning, result contracts, all Aggregate and Entity states, transition meaning, failure categories, command and query semantics, Event meaning and ordering, approval and disclosure binding, idempotency, provenance, validation policy, and read-model fields.

Adding an optional provider capability, optional projection field, or new normalized failure detail MAY be compatible when unknown values are safely handled. Changing authority, classification, Local First precedence, disclosure scope, required input, state meaning, acceptance semantics, retry safety, error meaning, or Event meaning is breaking and requires versioning, migration, consumer impact analysis, security review, and updated tests.

Provider adapters MAY be replaced without changing inner contracts when capability, timeout, cancellation, idempotency, normalization, provenance, and failure semantics remain compatible. Historical observations MUST retain their original meaning after provider or model removal.

---

# 38. Initial Implementation Baseline

The initial implementation MUST provide:

* all three Aggregates and Model Invocation Entity behavior
* all states, transitions, invariants, commands, Events, Repository Ports, and baseline queries in this document
* Local model catalog and provider-neutral invocation behind Ports
* Local First selection, Local fallback, bounded retry, timeout, cancellation, `Unknown`, and restart recovery
* immutable Context references and prompt-construction provenance
* normalization, validation, one accepted result, and complete provenance
* governed approval and Disclosure Package coordination for Frontier
* optimistic concurrency, idempotency, optional fenced leases, outbox, inbox, and audit
* classification, secret exclusion, prompt-injection and context-poisoning defenses, and Tool isolation
* acceptance, persistence, security, recovery, adapter, migration, compatibility, and architecture tests

---

# 39. Traceability Matrix

| Specification area | Primary upstream source |
| ------------------ | ----------------------- |
| Aggregates and invariants | `0350-AgentModel.md` Sections 6-8, 22-23, 65, 178-181 |
| States and transitions | `0350-AgentModel.md` Sections 11-12, 25-51, 66-67 |
| Commands and queries | `0350-AgentModel.md` Sections 112-131 |
| Events | `0350-AgentModel.md` Sections 132-135; `0370-EventModel.md` |
| Local First and escalation | `0220-ComponentModel.md` Sections 3 and 9; `0230-InteractionModel.md` Sections 10-11; `0350-AgentModel.md` Sections 18-20 and 64-77 |
| Provider and Tool boundaries | `0250-LayerArchitecture.md` Sections 11 and 25; `0350-AgentModel.md` Sections 147-153; `0440-ToolSpecification.md` Section 6 |
| Data and persistence | `0260-DataArchitecture.md` Sections 11-12 and 27-31; `0350-AgentModel.md` Sections 136-146 |
| Security and Human authority | `0290-SecurityArchitecture.md` Sections 14-19; `0350-AgentModel.md` Sections 156 and 158-165 |
| Retry and recovery | `0350-AgentModel.md` Sections 92-100 and 138-143 |
| Tests and evolution | `0350-AgentModel.md` Sections 191-199 |

---

# 40. References

* `AGENTS.md`
* `Agent09_Custom_GPT_Handoff.md`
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
* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0410-TaskSpecification.md`
* `docs/04-Specification/0420-WorkflowSpecification.md`
* `docs/04-Specification/0430-ExecutionSpecification.md`
* `docs/04-Specification/0440-ToolSpecification.md`
