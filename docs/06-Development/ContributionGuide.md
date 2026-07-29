# Contribution Guide

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Contribution Guide |
| Document ID | DEV-0620 |
| Version | 1.1.0 |
| Status | Draft |
| Owner | Agent09 Engineering Team |
| Authority | Contributor workflow guidance; Git, review, and document lifecycle authority remains with `AGENTS.md` and GOV-0050 |
| Depends On | `AGENTS.md`, `docs/00-Governance/0050-DocumentationProcess.md`; approved `docs/01-vision/0001-Vision.md`; current Draft Governance `0000`-`0050`, Architecture `0200`-`0290`, Domain `0300`-`0370`, Specification `0400`-`0470`, and ADR `ADR-0001`-`ADR-0002` baselines |
| Related | `0650-DevelopmentOverview.md`, `BuildProcess.md`, `CodingStandard.md`, `TestingStrategy.md`, `ReleaseProcess.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This guide defines how Humans and AI-assisted contributors propose, implement, review, and integrate Agent09 changes. Contributions MUST remain small, traceable, architecture-first, documentation-first, Local First, provider-neutral, and subject to Human authority.

## 2. Current State

The repository is currently establishing its documentation baseline. No .NET solution, source project, or test project is currently present in the repository, and no implementation is approved. Contributors MUST validate documentation and references now. The future `dotnet` workflow in `BuildProcess.md` becomes mandatory only after the solution and its supporting configuration are introduced.

No contributor should invent implementation structure to fill this gap. Source bootstrap requires approved Architecture and Specification alignment, practical test structure, and review of the first command-line build.

## 3. Scope and Non-Goals

This guide applies to documentation, source, tests, scripts, dependencies, generated assets, configuration templates, and release metadata.

It does not grant merge, publication, deployment, protected-branch, external-disclosure, or release authority. It does not select repository hosting, CI, review, or package-vendor products.

## 4. Authority and Conduct

Humans own intent, architecture acceptance, security decisions, approval, and final acceptance. AI MAY analyze, draft, implement, and suggest tests, but MUST NOT approve its own change, broaden scope, bypass controls, expose data externally, or represent unverified output as fact.

This guide does not independently define Git permission, branch protection, review authority, document status, or approval procedure. Contributors MUST follow `AGENTS.md` and `docs/00-Governance/0050-DocumentationProcess.md`; where this guide summarizes those rules, the governing sources control.

Contributors MUST communicate assumptions, uncertainties, test gaps, generated content, and material risks. Reviews address the work, not the person. Security concerns SHOULD be reported through the project-approved private channel when public disclosure would increase risk; this document intentionally does not invent a concrete channel.

## 5. Before Starting

1. Read repository instructions and the highest-authority documents relevant to the change.
2. Identify the requirement, defect, risk, or documentation gap and its stable references.
3. Inspect related Architecture, Domain, Specification, API, ADR, and Development documents.
4. Confirm the proposed owner and layer before selecting implementation details.
5. Identify security classification, Human approvals, external disclosure, migration, compatibility, and rollback impact.
6. Define observable acceptance criteria and required test categories before implementation.
7. Ask for a decision rather than silently resolving a material contradiction.

## 6. Documentation-First Change Flow

A behavioral or architectural change MUST update authoritative documentation before or with implementation. The contributor MUST:

1. State the desired outcome and non-goals.
2. Trace the outcome to Vision and Architecture.
3. Update Domain meaning and Specifications when behavior changes.
4. Create or update an ADR for significant choices, alternatives, trust boundaries, ownership, compatibility, provider dependence, or deployment consequences.
5. Define acceptance scenarios and failure behavior.
6. Implement only after the relevant contract is sufficiently approved for the contribution stage.
7. Keep implementation and documentation synchronized through review.

Editorial changes do not require artificial ADRs or tests, but MUST preserve meaning, links, metadata, and hierarchy.

## 7. Branch and Change Discipline

* Work MUST be based on the intended current integration revision.
* Each change SHOULD address one coherent outcome and remain reviewable.
* Unrelated formatting, renaming, dependency updates, and generated changes SHOULD be separated.
* Existing Human work and uncommitted changes MUST NOT be overwritten or discarded.
* History-rewriting, destructive Git operations, protected-branch writes, tags, and publishing require explicit Human authority under repository policy.
* Commits, when requested, SHOULD be logically complete and use concise imperative messages that explain the outcome.
* Secrets, credentials, private prompts, sensitive logs, and machine-specific configuration MUST NOT be committed.

## 8. Implementation Requirements

Contributions MUST comply with `CodingStandard.md`. In particular, they MUST preserve inward dependency direction, singular state ownership, Tool isolation, provider-neutral contracts, Local First routing, governed Frontier escalation, explicit security decisions, and normalized boundary failures.

A new provider or Tool MUST be added behind an existing or approved inner-owned capability contract. It MUST declare capabilities, permissions, side effects, cancellation, timeout, idempotency, health, failure normalization, configuration, secrets, compatibility, and tests. A provider-specific type MUST NOT become a Core contract merely for convenience.

## 9. Test and Build Requirements

Before review, contributors MUST run every applicable current gate. While the repository remains documentation-only, this means at minimum checking changed files, metadata, links, consistency, spelling or linting where tooling exists, and the scoped diff.

After source bootstrap, contributors MUST run the future local baseline in `BuildProcess.md` and all suites selected by `TestingStrategy.md`. If a gate cannot run, the contribution MUST state why, what evidence was obtained instead, the risk, and who must decide whether the gap is acceptable.

Tests MUST NOT silently contact Frontier AI, external services, or production-like resources. Controlled external tests require explicit configuration, least-privilege credentials, minimized data, and approval.

## 10. Change Description

Every reviewable change SHOULD provide:

* Problem and intended outcome.
* Scope and explicit non-goals.
* Requirement, document, Specification, issue, and ADR references.
* Architecture and security impact.
* User-visible, persisted-data, contract, and compatibility impact.
* Implementation summary without hiding important trade-offs.
* Verification commands and results.
* Known limitations and residual risks.
* Migration, rollout, observability, and rollback plan where applicable.
* AI assistance and external disclosure notes where policy requires them.

## 11. Review Expectations

At least one authorized Human MUST approve a merge. Additional domain, architecture, security, operations, or release approval MUST be obtained when ownership or risk requires it. Authors MUST NOT approve their own changes as the sole approval.

Reviewers MUST prioritize:

* Correctness against acceptance criteria.
* Compliance with the documentation hierarchy and applicable ADRs according to their declared status.
* Domain ownership and architecture boundaries.
* Security, privacy, Human approval, and Local First behavior.
* Failure, concurrency, retry, idempotency, cancellation, and recovery behavior.
* Compatibility, migration, deployment, and rollback.
* Test quality and missing negative evidence.
* Maintainability and unnecessary complexity.

Material review findings MUST be resolved or explicitly accepted by an authorized Human with rationale. CI success alone is not approval.

## 12. CI and Merge Gates

The repository's provider-neutral CI MUST run applicable documentation, build, analysis, test, dependency, and security checks from a clean workspace. Required checks MUST pass on the exact revision proposed for merge. Stale approval MUST be renewed after material changes.

Exceptions MUST be time-bounded and record the failed gate, reason, risk, compensating evidence, approver, and follow-up. Architecture or security controls MUST NOT be disabled as a convenience exception. Merge queues or equivalent serialization MAY be used, but no vendor mechanism is assumed.

## 13. Security Contributions

Security changes MUST include threat analysis, trust-boundary impact, safe defaults, abuse and denial tests, logging and audit treatment, secret handling, and rollback. Vulnerability fixes SHOULD avoid publishing exploit details before an approved disclosure decision. Test fixtures MUST use synthetic, non-secret data.

Dependencies and executable scripts are supply-chain changes. Their provenance, integrity, permissions, maintenance, license, transitive impact, and removal path MUST be reviewed.

## 14. Documentation Contributions

Documents MUST include metadata, purpose, scope, non-goals, normative language where appropriate, traceability, and review status. Links SHOULD be repository-relative. A document MUST NOT claim that future code, tests, commands, deployment, or approvals already exist. Superseded documents MUST remain traceable according to governance rather than being silently rewritten as historical fact.

## 15. Rollback and Recovery

Every change capable of altering persisted data, public contracts, security policy, deployment, packages, or external state MUST define rollback before merge. Rollback MUST account for irreversible migrations, unknown external state, mixed versions, and preservation of audit evidence. Reverting source is insufficient if data or external side effects cannot safely return to the prior state.

If a merged change causes harm, Humans retain authority to stop rollout, disable the affected optional capability, restore the last approved artifact and compatible data, or issue a corrective release. Evidence MUST be preserved for diagnosis.

## 16. Contributor Checklist

* [ ] The outcome, scope, and non-goals are clear.
* [ ] Relevant repository instructions and authoritative documents were read.
* [ ] Requirements, Specifications, ADRs, code, and tests are traceable.
* [ ] Documentation was updated before or with behavior.
* [ ] Architecture, ownership, Local First, and provider neutrality are preserved.
* [ ] Human authority, security, classification, secrets, and disclosure were considered.
* [ ] Success, rejection, failure, concurrency, and recovery paths are tested as applicable.
* [ ] Current applicable build and CI-equivalent checks pass.
* [ ] No unrelated or generated accidental changes are included.
* [ ] Compatibility, migration, rollout, and rollback are documented where applicable.
* [ ] Test gaps, assumptions, AI assistance, and residual risks are disclosed.
* [ ] Required Human approvals are present and current.

## 17. Semantic Ownership and Boundaries

This guide owns the practical sequence and evidence expected from a contributor. It does not own product intent, architecture, Domain meaning, expected behavior, Git authority, review authority, document lifecycle, release approval, or deployment permission. Contributors defer those decisions to the applicable upstream owner, `AGENTS.md`, GOV-0050, and authorized Humans.

## 18. Traceability

Upstream, every contribution MUST identify the governing instruction, Vision outcome, Architecture and Domain owner, Specification or API contract, and applicable ADR or Governance rule. Status and approval MUST be represented exactly as declared by those sources.

Downstream, change descriptions, document updates, implementation, tests, build evidence, review findings, migration records, and release records MUST preserve links to the initiating requirement or defect and to the exact revision reviewed. Contribution evidence does not itself grant merge, approval, publication, or release authority.

## 19. References

* `AGENTS.md`
* `docs/00-Governance/0000-DocumentHierarchy.md`
* `docs/00-Governance/0010-DocumentationStandard.md`
* `docs/00-Governance/0020-NamingConvention.md`
* `docs/00-Governance/0030-VersioningPolicy.md`
* `docs/00-Governance/0050-DocumentationProcess.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/06-Development/0650-DevelopmentOverview.md`
