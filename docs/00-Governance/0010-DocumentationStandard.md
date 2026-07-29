# Documentation Standard

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Documentation Standard |
| Document ID | GOV-0010 |
| Version | 1.0.0 |
| Status | Draft |
| Owner | Agent09 Maintainers |
| Authority | Repository documentation format and quality baseline |
| Depends On | `docs/00-Governance/0000-DocumentHierarchy.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This document defines enforceable content, metadata, language, formatting, traceability, and quality rules for Agent09 documentation. Through `AGENTS.md`, these rules are the current operating baseline while this document remains Draft.

## 2. Normative Language

The key words `MUST`, `MUST NOT`, `SHOULD`, `SHOULD NOT`, and `MAY` express requirement levels:

| Term | Meaning |
| --- | --- |
| MUST / MUST NOT | Mandatory or prohibited |
| SHOULD / SHOULD NOT | Expected unless a documented reason justifies deviation |
| MAY | Optional |

Normative terms MUST be used deliberately. Descriptive text MUST NOT be interpreted as permission to bypass an explicit prohibition.

## 3. Language

- Repository documents MUST be written in English.
- Korean MAY appear only where an existing applicable UI, localization, sample content, or Human requirement specifically requires Korean text.
- Domain and technical terms MUST preserve the capitalization defined by canonical documents.
- Prose SHOULD be direct, testable, and free of unexplained metaphor.
- Avoid ambiguous words such as "done," "automatic," "safe," "current," and "supports" unless the qualifying conditions are stated.

## 4. Required Metadata

Normative Governance, Vision, Architecture, Domain, Specification, API, Development, and ADR documents MUST declare metadata near the beginning.

Required fields:

| Field | Requirement |
| --- | --- |
| Document | Human-readable title |
| Document ID | Stable identifier, except established documents that predate IDs |
| Version | Document version under `0030-VersioningPolicy.md` |
| Status | One controlled status |
| Owner | Role responsible for content |
| Authority or Depends On | Scope of authority and/or upstream sources |
| Last Updated | `YYYY-MM-DD` date of material update |

Useful optional fields include `Primary Domain Source`, `Supersedes`, `Superseded By`, `Related ADRs`, and `Reviewers`.

Metadata MUST describe reality. An author MUST NOT set `Approved`, `Implemented`, or `Superseded` without evidence for that state.

## 5. Controlled Statuses

Use the statuses defined in `0000-DocumentHierarchy.md`: `Draft`, `Review`, `Approved`, `Implemented`, `Deprecated`, `Superseded`, and `Archived`.

- New documents start as `Draft` unless an authorized Human explicitly directs and records another status.
- Moving to `Review` means the author considers the document complete enough for review.
- Moving to `Approved` requires explicit Human approval of the identified version.
- Moving to `Implemented` requires verified implementation conformance and does not erase approval history.
- `Superseded` MUST identify the replacement.

## 6. Standard Structure

A normative document SHOULD contain, in this order where applicable:

1. Title.
2. Metadata.
3. Purpose.
4. Scope.
5. Non-goals.
6. Authority, principles, or upstream traceability.
7. Definitions or terminology.
8. Normative rules and contracts.
9. Examples, diagrams, or templates.
10. Security, compatibility, and operational considerations.
11. Validation or review checklist.
12. References.

Omit sections that add no value. Do not add empty placeholder headings to appear complete.

## 7. Headings and Markdown

- A file MUST have one level-one title unless an established file convention requires numbered level-one sections.
- Heading levels MUST not skip without a clear structural reason.
- Headings SHOULD be concise and use Title Case.
- Fenced code blocks MUST include a language such as `text`, `csharp`, `json`, or `bash` when known.
- Tables MUST have a header row and delimiter row, and each row MUST have the same logical number of columns.
- Lists SHOULD use `-` for unordered items and `1.` style for ordered items.
- Paths, identifiers, state names, commands, and code symbols SHOULD use inline code.
- Raw HTML SHOULD be avoided unless Markdown cannot express the requirement.
- Trailing whitespace and broken fence pairs are prohibited.

## 8. Links and References

- Internal links SHOULD be repository-relative.
- A reference MUST use the canonical path and exact case.
- References to a specific requirement SHOULD include its stable ID or section.
- A document MUST NOT link to a duplicate or historical file as current authority unless it explicitly explains why.
- External links SHOULD identify the external authority and SHOULD avoid becoming the only record of a critical decision.

Example:

```markdown
The Execution boundary is defined by
[`0330-ExecutionModel.md`](../03-Domain/0330-ExecutionModel.md).
```

## 9. Single Source of Truth

Define a concept once at its owning layer and reference it elsewhere.

- Vision owns purpose and principles.
- Architecture owns structural boundaries.
- Domain owns ubiquitous language, Aggregate meaning, and invariants.
- Specification owns implementation-ready behavior.
- API owns exposed representation.
- Development owns coding and verification practice.
- ADR owns rationale for a significant scoped decision.

A summary MAY repeat a concept for navigation but MUST identify the canonical source and MUST not broaden or narrow its meaning.

## 10. Traceability

Material requirements SHOULD be traceable in both directions.

A detailed document MUST identify:

- applicable upstream documents;
- related same-layer documents;
- expected downstream contracts or implementation areas;
- acceptance evidence or tests;
- related ADRs and known conflicts.

Specification requirements SHOULD use stable IDs such as `SPEC-0430-REC-004`. Governance requirements MAY use section references unless finer-grained IDs become necessary.

## 11. Diagrams and Examples

- Diagrams MUST agree with normative prose. Prose controls if a rendering ambiguity remains.
- Text diagrams SHOULD use ASCII unless the file already has a justified Unicode convention.
- Examples MUST be labeled illustrative when they are not normative.
- Placeholder provider names, class names, paths, and values MUST NOT be mistaken for selected implementation technology.
- Examples involving secrets MUST use obvious non-secret placeholders and MUST not resemble live credentials.

## 12. Dates, Versions, and Evidence

- Dates use `YYYY-MM-DD`.
- Versions follow `0030-VersioningPolicy.md`.
- Git commit IDs MAY be abbreviated for display but verification records SHOULD retain a resolvable value.
- Claims about build, test, commit, push, publication, or external state MUST identify verification evidence.
- A local commit MUST NOT be described as a successful remote push.

## 13. Document Template

```markdown
# <Title>

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | <Title> |
| Document ID | <PREFIX-NNNN> |
| Version | 0.1.0 |
| Status | Draft |
| Owner | <Owning role> |
| Depends On | `<canonical path>` |
| Last Updated | YYYY-MM-DD |

---

## 1. Purpose

<Why this document exists.>

## 2. Scope

<Included concerns.>

## 3. Non-Goals

<Explicit exclusions.>

## 4. Requirements

<Normative, testable rules.>

## 5. Verification

<How correctness is checked.>

## 6. References

- `<canonical path>`
```

## 14. Review Checklist

Before a document is called content-complete or moved to Review, verify:

- metadata is present and truthful;
- status is not overstated;
- canonical upstream documents were read;
- purpose, scope, and non-goals are clear;
- terms and capitalization match the Domain;
- normative statements are testable and non-contradictory;
- ownership and authority are explicit;
- Local First and Human authority are preserved where applicable;
- security, classification, secrets, and external state are addressed;
- links and exact path case are correct;
- headings, tables, lists, and fences are structurally sound;
- copied definitions were replaced with references where practical;
- completion is not confused with approval;
- affected downstream documents and tests are identified.

## 15. References

- `docs/00-Governance/0000-DocumentHierarchy.md`
- `docs/00-Governance/0020-NamingConvention.md`
- `docs/00-Governance/0030-VersioningPolicy.md`
- `docs/00-Governance/0050-DocumentationProcess.md`
- `docs/04-Specification/0400-SpecificationOverview.md`
