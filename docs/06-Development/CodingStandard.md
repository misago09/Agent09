# Coding Standard

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Coding Standard |
| Document ID | DEV-0610 |
| Version | 1.1.0 |
| Status | Draft |
| Owner | Agent09 Engineering Team |
| Authority | Repository coding and implementation-quality practice; subordinate to Governance naming and upstream contracts |
| Depends On | `AGENTS.md`; approved `docs/01-vision/0001-Vision.md`; current Draft Governance `0000`-`0050`, Architecture `0200`-`0290`, Domain `0300`-`0370`, Specification `0400`-`0470`, and ADR `ADR-0001`-`ADR-0002` baselines |
| Related | `0650-DevelopmentOverview.md`, `BuildProcess.md`, `ContributionGuide.md`, `TestingStrategy.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose and Current State

This standard defines the minimum quality rules for future Agent09 C# 12 and .NET 8 source code. No .NET solution, source project, or test project is currently present in the repository, and no implementation is approved; these rules govern source when it is introduced and guide review of the source bootstrap.

`MUST` and `MUST NOT` rules are enforceable through review, compiler settings, analyzers, architecture tests, or CI as tooling becomes available. Existing documentation remains authoritative over implementation convenience.

## 2. Scope and Non-Goals

This standard applies to production code, tests, build utilities, code generation inputs, and repository-owned scripts. It covers architecture, language use, API design, errors, concurrency, security, observability, and maintainability.

It does not prescribe exact project names, a database, a UI framework, an AI SDK, a logging vendor, a test framework, or a dependency-injection product. Such decisions require Specifications or ADRs when material.

## 3. Precedence

When rules conflict, contributors MUST apply this order:

1. Security and Human-authority requirements.
2. Approved Vision.
3. Applicable Architecture, Domain, and Specification baselines according to their declared status.
4. ADRs according to their declared status and approval record.
5. This standard and other Development documents.
6. Local implementation preference.

Ambiguity MUST be resolved in documentation rather than silently encoded.

## 4. Architecture Rules

* Domain MUST depend only on runtime primitives and explicitly approved foundational libraries.
* Application MUST coordinate use cases through Domain types and inner-owned ports; it MUST NOT reference concrete Infrastructure, Integration, Hosting, or Presentation implementations.
* Infrastructure and Integration MUST implement inner-owned contracts and MUST NOT own Domain policy.
* External SDK, wire, database, COM, process, and provider types MUST NOT cross provider-neutral boundaries.
* Presentation MUST invoke Application commands and queries, not repositories or Tools directly.
* Hosting MUST select concrete implementations only in the composition root and MUST NOT contain business policy.
* Tools MUST NOT invoke other Tools or mutate Task, Workflow, Execution, approval, or Knowledge state.
* Workflow coordination, Execution management, and Tool Invocation MUST retain separate ownership as defined by the current Draft Architecture, Domain, and Specification baselines and summarized as a proposal in Draft `ADR-0002`.
* AI access MUST pass through the Reasoning Engine boundary. Local is the default; Frontier use MUST be governed and explicit.
* Material dependency-direction rules MUST be automated with architecture tests once projects exist.

## 5. C# and Project Baseline

Production projects MUST target .NET 8 and C# 12, enable nullable reference types, implicit or explicit usings consistently, deterministic output, and warnings-as-errors. Unsafe code, preview language features, native interop, reflection-based activation, dynamic code generation, or suppressed analyzers require a documented need and focused review.

Source files MUST use the repository formatter. Manual style preferences MUST NOT conflict with formatter or analyzer configuration.

## 6. Naming and Organization

All repository, document, Domain, contract, branch, commit, and C# naming MUST apply `docs/00-Governance/0020-NamingConvention.md`. This section narrows coding practice only and MUST NOT create alternate names for upstream concepts or stable identifiers.

* Namespaces MUST communicate architectural ownership and MUST NOT imitate an external provider in Core.
* Types and public members use `PascalCase`; parameters and local variables use `camelCase`; interfaces use the established `I` prefix.
* Asynchronous methods returning `Task`, `ValueTask`, or asynchronous streams MUST use the `Async` suffix except framework-defined signatures.
* Boolean names SHOULD read as predicates, such as `isApproved` or `CanRetry`.
* Units and time basis MUST be explicit where ambiguity is possible, such as `timeoutMilliseconds` or `occurredAtUtc`.
* One file SHOULD contain one primary type. File and type names SHOULD match.
* Generic names such as `Manager`, `Helper`, `Utility`, `Common`, and `Data` MUST NOT be used without a precise, bounded responsibility.

## 7. Type and API Design

* Public APIs MUST be derived from approved contracts and kept as small as practical.
* Domain concepts with identity, validation, or units SHOULD use explicit value types rather than primitive strings and numbers.
* Invalid Domain state MUST be unrepresentable where practical and always rejected at the owning boundary.
* Mutable collections MUST NOT be exposed directly from Domain objects.
* Provider-neutral result and error contracts MUST use stable semantic categories, not external exception types.
* Optionality MUST be represented intentionally; `null`, absence, unknown, and empty MUST NOT be conflated.
* Public members MUST document behavior, errors, cancellation, idempotency, thread safety, and side effects where not obvious.
* Breaking public or persisted-contract changes MUST include versioning and migration analysis.

## 8. Functions and Control Flow

Methods MUST have one coherent responsibility and make authorization, validation, state mutation, and external side effects distinguishable. Guard clauses SHOULD reject invalid inputs early. Deep nesting, hidden global state, boolean control flags with unclear meaning, and side effects in property accessors SHOULD be avoided.

Comments MUST explain intent, invariants, trade-offs, or non-obvious safety constraints. They MUST NOT restate syntax. Dead code and commented-out implementations MUST be removed; history belongs in version control.

## 9. Asynchrony, Cancellation, and Time

* I/O and long-running operations MUST be asynchronous where the underlying operation supports it.
* `CancellationToken` MUST be accepted and propagated through cancellable boundaries.
* Library code MUST NOT block on asynchronous operations with `.Result`, `.Wait()`, or equivalent.
* Cancellation, timeout, failure, and unknown external state MUST remain distinct outcomes.
* Time MUST come from an injectable inner-owned clock abstraction when behavior depends on it.
* Deadlines and timestamps MUST use an unambiguous UTC representation; elapsed time SHOULD use a monotonic source.
* `async void` is prohibited except framework event handlers, which MUST contain explicit failure handling.

## 10. Concurrency and Idempotency

* Shared mutable state MUST have one documented owner and an explicit synchronization strategy.
* Mutable Aggregates MUST use expected versions and reject stale writes; blind overwrite is prohibited.
* Retried or duplicate-delivery operations MUST define idempotency scope, key, and prior-result behavior.
* Locks MUST be narrowly scoped and MUST NOT be held across external I/O.
* Concurrent collections do not by themselves make multi-step operations atomic.
* Background work MUST be owned, cancellable, observable, bounded, and awaited during orderly shutdown where required.
* Unknown results from non-idempotent external operations MUST be reconciled before retry.

## 11. Errors and Recovery

Expected rejection and failure MUST use explicit result semantics where they cross component boundaries. Exceptions are for exceptional implementation failures and MUST be translated at boundaries. Code MUST NOT catch broad exceptions merely to continue, discard evidence, or return success.

Error output MUST preserve correlation and a safe Human-readable summary while protecting sensitive diagnostics. Retries MUST be bounded, policy-controlled, and limited to classified retryable failures. Recovery logic MUST preserve prior attempts and audit evidence.

## 12. Security and Privacy

* Inputs from Humans, repositories, Tools, models, files, networks, and external services MUST be treated as untrusted and validated.
* Authorization MUST be enforced before protected mutation, execution, or disclosure; authentication alone is insufficient.
* Approval MUST be explicit, scope-bound, current, attributable, and never inferred from AI output, events, or silence.
* Secrets MUST be represented by references, resolved only at an authorized adapter, and never logged, persisted as ordinary data, placed in prompts, or returned in normal results.
* Paths MUST be canonicalized and bounded to authorized roots. Structured process arguments MUST be preferred to shell-string construction.
* External disclosure MUST be denied by default, minimized, classified, approved where required, and auditable.
* Logs and telemetry MUST be structured, redacted before export, and free from unbounded payloads and high-cardinality sensitive values.
* Security-sensitive comparisons, random values, and cryptographic operations MUST use approved runtime or reviewed libraries rather than custom algorithms.

## 13. Dependency Rules

Every dependency MUST have a defined purpose, owner, license, provenance, maintained version, and security posture. Additions MUST be justified against using the .NET base class library or an existing dependency. Provider libraries MUST remain in adapters. Package updates MUST be reviewable and MUST NOT combine unrelated behavioral change without reason.

Static service location, ambient mutable singletons, and hidden environment-variable reads are prohibited outside explicit Hosting or Infrastructure boundaries. Dependencies SHOULD be supplied through constructors or narrow operation parameters.

## 14. Observability and Audit

Operations SHOULD preserve stable correlation, causation, operation, attempt, and actor identifiers. Logs MUST describe semantic events rather than concatenate arbitrary payloads. Audit records are distinct from logs and MUST be emitted for security- or authority-relevant actions according to Specifications.

Domain entities SHOULD communicate facts through results and Domain Events rather than logging directly. Observability failure MUST NOT silently change a Domain outcome, except where mandatory audit failure requires fail-closed behavior.

## 15. Tests and Generated Code

Every behavioral change MUST include tests at the lowest effective level and any required contract or acceptance level. Tests MUST follow `TestingStrategy.md`, remain deterministic, and avoid real external providers unless explicitly classified as controlled integration tests.

Generated code MUST have a tracked generator or specification, reproducible invocation, clear ownership, and reviewable output. Generated files MUST NOT be manually edited. AI-generated code is not trusted or exempt; a Human MUST review it and the normal validation gates MUST pass.

## 16. Enforceability

Once source exists, CI MUST enforce formatter compliance, compiler warnings, analyzers, dependency direction, tests, and secret checks. A suppression or exception MUST identify scope, rationale, owner, risk, and removal condition. Permanent architecture exceptions require an ADR.

## 17. Review Checklist

* [ ] The change traces to approved documentation and does not silently redefine it.
* [ ] Layer direction, state ownership, and provider-neutral boundaries are preserved.
* [ ] Names and APIs express Domain meaning and avoid unnecessary surface area.
* [ ] Nullability, errors, cancellation, timeout, concurrency, and idempotency are explicit.
* [ ] Inputs, paths, commands, outputs, authorization, approval, and secrets are safe.
* [ ] Local First and Human authority remain enforceable.
* [ ] Tests cover success, rejection, failure, and relevant recovery behavior.
* [ ] Diagnostics are useful, correlated, and redacted.
* [ ] Dependencies and suppressions are justified.
* [ ] Documentation and migration guidance are updated where required.

## 18. Semantic Ownership and Boundaries

This document owns coding practice for implementing existing contracts. Governance owns repository naming and documentation rules; Architecture and Domain own boundaries and meaning; Specifications and APIs own required and exposed behavior. Coding conventions MUST conform to those upstream contracts and MUST NOT alter them through implementation preference.

## 19. Traceability

Upstream, each coding rule derives from Governance, the approved Vision, canonical Architecture and Domain definitions, applicable Specifications, and accepted ADR decisions according to their status. A conflict or gap MUST be corrected at the owning layer rather than encoded silently.

Downstream, source, project configuration, analyzers, architecture checks, code review, and tests MUST map material enforcement to this standard and the upstream contract being protected. Exceptions MUST remain traceable to their scope, rationale, owner, risk, removal condition, and any required ADR.

## 20. References

* `AGENTS.md`
* `docs/00-Governance/0000-DocumentHierarchy.md`
* `docs/00-Governance/0010-DocumentationStandard.md`
* `docs/00-Governance/0020-NamingConvention.md`
* `docs/00-Governance/0050-DocumentationProcess.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/06-Development/0650-DevelopmentOverview.md`
* `docs/07-ADR/ADR-0001.md`
* `docs/07-ADR/ADR-0002.md`
