# Testing Strategy

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Testing Strategy |
| Document ID | DEV-0640 |
| Version | 1.1.0 |
| Status | Draft |
| Owner | Agent09 Engineering Team |
| Authority | Repository verification methods and evidence practice; Specifications own expected behavior |
| Depends On | `AGENTS.md`, `docs/00-Governance/0000-DocumentHierarchy.md`, `docs/00-Governance/0050-DocumentationProcess.md`; approved `docs/01-vision/0001-Vision.md`; current Draft Architecture and Security `0200`-`0290`, Domain `0300`-`0370`, Specification `0400`-`0470`, and ADR `ADR-0001`-`ADR-0002` baselines |
| Related | `0650-DevelopmentOverview.md`, `BuildProcess.md`, `CodingStandard.md`, `ContributionGuide.md`, `ReleaseProcess.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This strategy defines how Agent09 will prove correctness, boundary integrity, security, concurrency safety, recoverability, and acceptance. Specifications own expected observable behavior; this strategy owns verification methods and evidence. Tests are executable evidence for documented contracts and do not replace Human judgment or authoritative documentation.

## 2. Current State

No .NET solution, source project, or test project is currently present in the repository, no test framework is selected, and no implementation is approved. The categories and gates below define the required future baseline. Current changes MUST be validated through document review, metadata and link checks, traceability review, and consistency with approved upstream documents. Test counts, coverage values, framework names, and project paths MUST NOT be invented before the source bootstrap defines them.

## 3. Scope and Non-Goals

This strategy covers Domain, Application, contract, integration, security, concurrency, recovery, architecture, and acceptance testing, plus test data, environments, CI, evidence, and defect handling.

It does not select a test framework, mocking library, CI vendor, external provider, database, coverage product, or numerical performance target. It does not claim that passing tests authorizes release or replaces exploratory Human review.

## 4. Principles

1. Every material requirement MUST have identifiable automated or explicitly manual verification.
2. Tests MUST be deterministic, isolated, repeatable, and clear about the behavior they prove.
3. The lowest effective test level SHOULD carry most behavioral cases; cross-boundary risks require higher-level proof.
4. Domain tests MUST run without filesystem, network, database, clock, process, AI, or Tool dependencies.
5. Local providers and local fakes are the default. Frontier and remote systems MUST never be implicit test fallbacks.
6. External output, including model and Tool output, MUST be treated as untrusted test input.
7. Human approval and security decisions MUST be tested as explicit boundaries, never inferred outcomes.
8. Flaky tests are defects. Automatic retry MAY collect diagnostics but MUST NOT conceal the original failure.
9. Production defects MUST add regression evidence at the lowest effective level and at the escaped boundary when warranted.

## 5. Test Portfolio

### 5.1 Domain Testing

Domain tests MUST prove Aggregate invariants, value objects, state transitions, ownership, version behavior, Domain Events, policy decisions, invalid transitions, terminal states, and distinctions among failure, timeout, cancellation, rejection, and unknown state.

They MUST use deterministic inputs and require no outer-layer test doubles. Transition tables and policy decision tables SHOULD generate positive and negative cases. Property-based or generative techniques SHOULD be used where broad invariant coverage adds value.

### 5.2 Application Testing

Application tests MUST prove use-case orchestration against controlled port doubles. They cover authorization ordering, validation, Aggregate loading and saving, transaction intent, outbox intent, approval enforcement, Local First routing, governed escalation, retries, cancellation propagation, timeout ownership, error translation, audit intent, and correlation.

Application tests MUST assert outcomes and relevant interactions without coupling to private method order. They MUST prove that rejected requests do not cause unauthorized persistence or external side effects.

### 5.3 Contract Testing

Contract tests MUST verify every implementation of a provider-neutral port against one reusable behavioral contract. Required contracts include, when introduced, persistence, Tool, AI provider, event transport, artifact, clock, identity, secret-reference, and remote-worker boundaries.

Contract suites MUST cover request and response shape, semantic errors, cancellation, timeout, idempotency, correlation, classification, bounds, malformed external output, compatibility, and provider-type containment. Adapter-specific tests MAY add behavior but MUST NOT weaken the shared contract.

Persisted, serialized, Event, extension, and public API contracts MUST include compatibility fixtures for supported versions. Golden files MUST be reviewed, minimal, deterministic, and updated only with intentional contract approval.

### 5.4 Integration Testing

Integration tests verify real Agent09 adapters with controlled instances of their technical dependencies. They MUST cover persistence and migrations, filesystem boundaries, process execution, event transport, serialization, configuration, secret-reference resolution, local AI adapters, Tools, and platform-specific integrations as applicable.

Integration environments MUST be isolated, disposable or resettable, bounded, and use synthetic data and least-privilege identities. Tests requiring Windows applications, GPU hardware, remote workers, package sources, or external services MUST be tagged by capability and skipped with an explicit reported reason when unavailable; required release environments MUST run their applicable tags.

No integration test may contact a production resource. External provider tests require explicit endpoint allowlisting, cost and timeout limits, minimized disclosure, and Human approval under policy.

### 5.5 Security Testing

Security tests MUST derive from `0290-SecurityArchitecture.md`, relevant Specifications, and a current threat analysis. They cover:

* Authentication and authorization denial, scope, expiration, and confused-deputy cases.
* Human approval binding, revocation, stale approval, changed scope, and self-approval prevention.
* Secret exclusion from prompts, logs, Events, results, persistence, artifacts, and errors.
* Input validation, path traversal, symlink escape, command injection, unsafe shell construction, output bounds, and resource exhaustion.
* Prompt injection and malicious repository, MCP, Tool, model, package, and extension content.
* Data classification, redaction, Local First routing, Frontier disclosure minimization, and provider binding.
* Least privilege, extension trust, network restrictions, audit integrity, dependency risk, and secure failure.

Negative tests MUST prove denied actions have no protected side effect. Security regression tests MUST avoid including live exploits, credentials, or sensitive production data in normal logs and artifacts.

### 5.6 Concurrency Testing

Concurrency tests MUST prove optimistic version conflicts, duplicate command and Event handling, idempotency-key conflicts, lease ownership, bounded queues, backpressure, cancellation races, timeout races, late results, out-of-order messages, and serialized repository writes.

Tests MUST coordinate concurrency with barriers, controllable clocks, controlled schedulers, or explicit synchronization rather than arbitrary sleeps. Repeated stress runs MAY supplement deterministic tests but MUST report seeds, iteration counts, timing, and environment. Tests MUST prove stale decisions are not blindly retried and non-idempotent unknown state is not duplicated.

### 5.7 Recovery Testing

Recovery tests MUST simulate process interruption, Tool crash, provider loss, storage failure, event-publication failure, duplicate delivery, partial persistence, expired approval, corrupted or stale state, connection loss, and restart.

They MUST verify durable intent, preserved Attempt and Invocation history, outbox/inbox behavior where used, authoritative external-state reconciliation, safe retry classification, compensation, Human decision points, audit continuity, backup restore, migration recovery, and explicit unknown state. Cancellation MUST NOT be asserted as rollback.

### 5.8 Architecture Testing

Architecture tests MUST enforce compile-time and dependency rules after project structure exists. At minimum they prove:

* Domain has no dependency on outer layers, frameworks, provider SDKs, or logging implementations.
* Application does not depend on concrete Infrastructure, Integration, Hosting, or Presentation.
* External SDK types do not enter Domain, Application, or provider-neutral contracts.
* Presentation does not access Infrastructure or Tools directly.
* Tools do not depend on other Tools or Core state owners.
* Workflow, Execution, and Tool Invocation ownership remains separated.
* AI provider access is isolated behind the Reasoning Engine contract.
* Composition occurs in Hosting rather than Domain or Application.

Review remains necessary for semantic ownership that static dependency analysis cannot prove.

### 5.9 Acceptance Testing

Acceptance tests MUST derive from approved Specification acceptance contracts and describe externally observable outcomes. They cover the happy path and applicable invalid input, invalid state, authorization denial, approval denial, classification denial, concurrency conflict, duplicate request, timeout, cancellation, retry, recovery, unknown external state, persistence failure, integration failure, Event publication, and audit behavior.

Critical acceptance scenarios MUST demonstrate that a Human can understand status, approve or reject, cancel, inspect evidence, and recover safely. Local First operation MUST be proven without Frontier connectivity. Frontier scenarios, when required, MUST use governed test disclosure or a contract-faithful local substitute; a substitute does not prove a real provider integration.

## 6. Additional Test Types

Smoke tests SHOULD prove that a release artifact installs or starts, reports version and readiness, and performs one safe local operation. Performance and resource tests SHOULD verify documented latency, throughput, memory, queue, timeout, and backpressure requirements once measurable targets exist. Exploratory, accessibility, usability, and platform-compatibility testing MUST be planned where the selected Presentation and deployment modes require them.

## 7. Test Structure and Naming

The source bootstrap MUST define test-project boundaries that mirror logical ownership without allowing production dependency violations. Tests SHOULD use names that state behavior and expected outcome. A test MUST arrange only relevant facts, perform one meaningful action, and assert observable outcomes and required side effects.

Shared test utilities MUST remain small and must not hide important Domain setup or assertions. Builders MUST produce valid objects by default and require explicit actions for invalid-state cases. Test-only production hooks are prohibited unless the same seam has a legitimate architectural purpose.

## 8. Test Doubles

Use the simplest double that preserves the contract:

* Fakes for deterministic in-memory behavior with meaningful state.
* Stubs for controlled responses.
* Spies for required boundary evidence.
* Mocks only where interaction is itself contractual.

Doubles MUST NOT return behavior impossible under the real contract. Contract tests MUST detect drift between fakes and real adapters. Time, identifiers, randomness, filesystem, process execution, and provider invocation SHOULD be controlled through inner-owned ports when behavior depends on them.

## 9. Test Data and Security

Test data MUST be synthetic, minimal, classification-safe, and free of production secrets or personal data. Credentials MUST come from an approved ephemeral secret mechanism and be scoped to test resources. Captured prompts, screenshots, logs, traces, and failure artifacts MUST be redacted, access-controlled, and retained only as needed.

Each test MUST clean up owned resources or use disposal that makes leftovers identifiable. Cleanup MUST NOT hide the primary failure. Destructive tests require isolated targets and explicit authorization.

## 10. Determinism and Flakiness

Tests MUST control time, random seeds, culture, time zone, ordering, ports, and environment where these affect behavior. Network, hardware, and external-provider variability MUST be isolated to tagged suites. Fixed delays SHOULD NOT be used to coordinate correctness.

A flaky required test blocks confidence. It MUST be fixed, or quarantined only through a time-bounded, owned exception that preserves failure visibility and defines replacement evidence. Quarantine MUST NOT silently reduce release criteria.

## 11. Coverage and Quality

Coverage is diagnostic evidence, not a release goal by itself. The source bootstrap MAY set measured thresholds after a baseline exists, but thresholds MUST NOT encourage trivial assertions. Every Domain invariant, security boundary, state transition, recovery rule, and public contract MUST have meaningful behavioral evidence regardless of aggregate percentage.

Mutation testing, property-based testing, fuzzing, and fault injection SHOULD be adopted selectively for high-risk policies, parsers, boundary normalization, concurrency, and recovery.

## 12. CI Test Tiers

The provider-neutral CI baseline SHOULD use these tiers:

| Tier | Trigger | Required content |
| --- | --- | --- |
| Fast validation | Every proposed change | Documentation, format, static analysis, architecture, Domain, Application, and fast contract tests |
| Full validation | Merge candidate | Release build plus all deterministic contract and local integration tests |
| Capability validation | Relevant change or scheduled run | Platform, application, GPU, worker, or approved external adapter tests |
| Release validation | Exact release candidate | Full suite, security, recovery, migration, acceptance, smoke, and artifact tests |

CI MUST report executed, skipped, quarantined, failed, and retried tests separately. Required tests MUST NOT be skipped because a capability was accidentally unavailable; the environment is then not release-ready. Test evidence MUST bind to the exact revision and, for release, exact artifact digests.

## 13. Failure Handling

A test failure MUST preserve the test identity, seed or inputs, revision, environment, relevant correlation, and safe diagnostics. The first failure remains visible after retries. Contributors MUST determine whether the defect is in production behavior, test expectation, environment, or documentation. Changing an expected result merely to make CI pass is prohibited unless the authoritative contract is intentionally changed and approved.

## 14. Traceability

Upstream, verification MUST derive expected behavior from the applicable Specification and preserve Architecture, Domain, security, Governance, and ADR constraints according to their status. A test expectation MUST NOT silently create or change product behavior.

Downstream, test cases, fixtures, manual procedures, CI results, defect records, build evidence, and release evidence MUST identify the contract and exact revision or artifact they verify. Material tests SHOULD carry or be mapped to stable requirement, Specification, threat, ADR, and defect identifiers. The maintained trace must support both directions:

```text
Requirement -> acceptance scenario -> test(s) -> build/release evidence
Test failure -> behavior -> requirement/contract -> owning component
```

Manual acceptance evidence MUST record actor, date, revision or artifact, environment, procedure, result, and retained evidence.

## 15. Exit Criteria

A change is test-complete only when:

* Applicable required suites pass on the candidate revision.
* No unexplained skipped or flaky required tests remain.
* New and changed requirements have traceable evidence.
* Security, concurrency, recovery, architecture, and acceptance risks are covered where applicable.
* Test data and artifacts satisfy security policy.
* Known gaps have explicit Human acceptance, owner, expiry, and compensating evidence.

## 16. Test Checklist

* [ ] Tests derive from approved behavior and stable references.
* [ ] The lowest effective test level covers the behavior.
* [ ] Domain and Application tests remain independent of external systems.
* [ ] Provider implementations pass shared contract tests.
* [ ] Integration resources are isolated, bounded, and non-production.
* [ ] Security denial proves absence of protected side effects.
* [ ] Concurrency uses deterministic coordination rather than sleeps.
* [ ] Recovery covers interruption, duplicate delivery, and unknown state.
* [ ] Architecture boundaries are statically enforced where possible.
* [ ] Acceptance tests prove Human authority and offline Local First behavior.
* [ ] Cancellation, timeout, failure, and rollback are not conflated.
* [ ] Results distinguish passed, failed, skipped, quarantined, and retried tests.
* [ ] Evidence binds to the exact revision and release artifact.

## 17. Semantic Ownership and Boundaries

This strategy owns selection of verification levels, test methods, evidence quality, and test-result reporting. Specifications own expected behavior; Domain owns invariants and meaning; Architecture owns boundaries; authorized Humans own acceptance and release decisions. Test code and passing results MUST NOT redefine those sources or grant approval.

## 18. References

* `AGENTS.md`
* `docs/00-Governance/0000-DocumentHierarchy.md`
* `docs/00-Governance/0010-DocumentationStandard.md`
* `docs/00-Governance/0050-DocumentationProcess.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/06-Development/0650-DevelopmentOverview.md`
* `docs/07-ADR/ADR-0001.md`
* `docs/07-ADR/ADR-0002.md`
