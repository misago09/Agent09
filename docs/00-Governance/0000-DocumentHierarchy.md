# Document Hierarchy

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Document Hierarchy |
| Document ID | GOV-0000 |
| Version | 1.1.0 |
| Status | Draft |
| Owner | Agent09 Maintainers |
| Authority | Repository documentation governance baseline |
| Depends On | `AGENTS.md`, `docs/01-vision/0001-Vision.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This document defines the authority, responsibility, precedence, and traceability of Agent09 repository documents. It prevents lower-level documents or implementation convenience from silently changing upstream intent.

The rules use the normative terms defined in `0010-DocumentationStandard.md`. This document is itself `Draft`; it governs agent work through `AGENTS.md` as the current repository baseline but does not claim formal Human approval.

## 2. Governing Principles

1. Mandatory law, security controls, repository protection, and organization policy take precedence over all repository and Human instructions.
2. Human product authority is final within authorized scope.
3. One material fact SHOULD have one authoritative definition.
4. A lower layer MUST conform to applicable higher layers.
5. A cross-reference MUST be preferred over a copied, independently maintained definition.
6. Document status MUST be considered before relying on content as approved authority.
7. Repository reality MUST be reported accurately, including branch, status, verification, and incomplete work.
8. A conflict MUST be exposed and resolved; it MUST NOT be hidden by silent interpretation.

## 3. Documentation Layers

Agent09 preserves this established logical hierarchy:

```text
Governance and Security Constraints
              |
              v
Vision -> Architecture -> Domain -> Specification -> API -> Implementation -> ADR
              \_____________ Development Practice ______________/
```

Governance is cross-cutting: it defines how documents are controlled. Security constraints are also cross-cutting and take precedence when an otherwise valid instruction would violate a mandatory control.

Development is a cross-cutting downstream practice layer. It consumes applicable Architecture, Domain, Specification, API, ADR, and security requirements and owns build, coding, testing, contribution, and release practice. Development MUST NOT redefine upstream semantics, change authority precedence, grant approval, or treat successful build, test, contribution, or release activity as approval.

| Layer | Primary question | Defines | Must not define |
| --- | --- | --- | --- |
| Governance | How is engineering information controlled? | authority, status, naming, versioning, process | product behavior that belongs downstream |
| Vision | Why does Agent09 exist? | mission, principles, outcomes, non-goals | implementation detail |
| Architecture | What is the system structure? | boundaries, ownership, layers, interactions, deployment, security | concrete classes, payloads, schemas |
| Domain | What do concepts mean? | ubiquitous language, Aggregates, invariants, states, Events | framework and provider choices |
| Specification | What observable behavior is required? | commands, queries, policies, Ports, errors, acceptance | arbitrary technology choices |
| API | How is a contract exposed? | transport, methods/endpoints, serialization, compatibility | weakened Domain or Specification rules |
| Development | How is conforming engineering work performed and evidenced? | build, coding, testing, contribution, and release practice | upstream semantics, authority precedence, or approval |
| Implementation | How is the approved contract realized? | code, configuration, migrations, tests | unauthorized changes to upstream meaning |
| ADR | Why was a significant decision made? | context, options, decision, consequences | silent replacement of governing documents |

ADR appears after Implementation in the established document map because ADRs preserve significant decisions across the lifecycle. An Approved ADR MAY authorize a scoped architectural or implementation decision, but the affected normative documents MUST be updated or explicitly reference the ADR. An ADR does not silently override Governance, security, or Vision.

Development's cross-cutting placement does not add or reorder an authority level in Section 5. A Development document applies upstream requirements as engineering practice and evidence; it does not supersede the source that defines those requirements.

## 4. Canonical Locations

| Content | Canonical location |
| --- | --- |
| Repository agent rules | `AGENTS.md` |
| Governance | `docs/00-Governance/` |
| Approved Vision | `docs/01-vision/0001-Vision.md` |
| Architecture | `docs/02-architecture/` |
| Domain | `docs/03-Domain/` |
| Specification | `docs/04-Specification/` |
| API | `docs/05-API/` |
| Development | `docs/06-Development/` |
| ADR | `docs/07-ADR/` |

Exact path case is significant. Files under `docs/02-architecture/old/` are historical. The malformed `docs/00-Governance/0210-SystemContext.md` and `0220-ComponentModel.md` are non-canonical duplicates; canonical Architecture files with those names are under `docs/02-architecture/`.

## 5. Authority Order

When two instructions apply, use this order:

1. Mandatory law, security controls, repository protection, and organization policy.
2. Explicit current Human instruction within its authorized scope.
3. Approved Governance and approved security documents.
4. Approved Vision.
5. Approved Architecture.
6. Approved Domain.
7. Approved Specification.
8. Approved API contract.
9. Approved scoped ADR and documented implementation baseline.
10. Draft documents, handoffs, plans, generated material, comments, summaries, indexes, and Memory.

Human authority remains final for product intent, direction, approval, and acceptance within authorized scope. An explicit Human instruction does not make an unavailable permission available and does not override mandatory law, security controls, repository protection, or organization policy. The system MUST reject such an operation and explain the constraint.

Within the same status and layer, the more specific document controls its scope. If specificity is unclear, the later version does not automatically win; ownership and explicit supersession MUST be checked.

## 6. Status and Authority

| Status | Meaning | Normative use |
| --- | --- | --- |
| Draft | Under definition | Current design input; not formal approval |
| Review | Stable enough for review | Candidate baseline; not approved |
| Approved | Explicitly accepted by authorized Human owner | Normative within scope |
| Implemented | At least one verified implementation conforms | Does not replace approval |
| Deprecated | Still available but discouraged | New dependencies SHOULD avoid it |
| Superseded | Replaced by identified document/version | Historical only |
| Archived | Retained outside active use | Historical only |

`Implemented` and `Approved` describe different facts. A Draft can have code; that does not approve either the document or code. Approval MUST be explicit and recorded in metadata or an approval record.

## 7. Completion and Approval

**Document completion** means the requested content is present, coherent, nonempty, checked for obvious Markdown defects, and verified against its acceptance scope.

**Document approval** means an authorized Human has explicitly accepted a specific document version and scope, and that decision is recorded.

Completion does not imply:

- review occurred;
- approval was granted;
- implementation exists;
- tests pass;
- release occurred;
- remote Git state was updated.

A progress report MAY say "authored," "content complete," or "verified" for a Draft. It MUST NOT call the Draft approved or final.

## 8. Upstream and Downstream Rules

A downstream document MUST:

- list applicable upstream dependencies;
- preserve upstream terms and ownership;
- identify requirement or section sources where practical;
- make no silent change to Human authority, Local First, classification, or trust boundaries;
- identify downstream documents and tests affected by material change.

When an upstream gap blocks downstream precision, the author MUST record the gap, choose no unsafe interpretation, and request an upstream correction or ADR. A narrow compatibility mapping MAY be specified when needed to make an existing concept operable, as in `0430-ExecutionSpecification.md`, but it MUST not grant new authority.

## 9. Conflict Resolution

For a conflict:

1. Identify each source by path, version, status, and relevant section.
2. Determine whether the conflict is real, scoped, or only terminological.
3. Apply status, authority, security, and specificity rules.
4. Preserve the safest currently valid behavior.
5. Record the required correction, migration, or ADR.
6. Obtain Human approval when meaning, authority, security, or compatibility changes.
7. Update all affected traceability after resolution.

Implementation MUST NOT be used as proof that a conflicting Draft document is wrong. Repository reality is evidence of current behavior, not automatic authority to redefine intended behavior.

## 10. Example

If a Draft Specification defines a state name that differs from an older Draft Architecture projection:

- the detailed Domain definition remains the primary source for Domain meaning;
- the Specification MAY define an explicit compatibility projection;
- neither document is reported as Approved;
- the discrepancy is recorded for upstream correction or ADR;
- implementation preserves both authoritative detail and required compatibility until resolved.

## 11. References

- `AGENTS.md`
- `docs/00-Governance/0010-DocumentationStandard.md`
- `docs/00-Governance/0030-VersioningPolicy.md`
- `docs/00-Governance/0050-DocumentationProcess.md`
- `docs/01-vision/0001-Vision.md`
- `docs/04-Specification/0400-SpecificationOverview.md`
