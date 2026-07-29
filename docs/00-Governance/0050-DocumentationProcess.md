# Documentation Process

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Documentation Process |
| Document ID | GOV-0050 |
| Version | 1.0.0 |
| Status | Draft |
| Owner | Agent09 Maintainers |
| Authority | Repository document lifecycle and change-control baseline |
| Depends On | `docs/00-Governance/0000-DocumentHierarchy.md`, `docs/00-Governance/0010-DocumentationStandard.md`, `docs/00-Governance/0020-NamingConvention.md`, `docs/00-Governance/0030-VersioningPolicy.md`, `docs/00-Governance/0040-Glossary.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This document defines how Agent09 documentation is proposed, authored, reviewed, approved, implemented, verified, changed, and retired. It also defines the practical Git branch policy for documentation without overstating current repository protection.

## 2. Principles

1. Document before code.
2. Read canonical upstream documents before writing downstream content.
3. Preserve Human authority, Local First, ownership, classification, and security boundaries.
4. Keep one authoritative definition and use traceable references.
5. Make the smallest coherent change.
6. Separate completion, review, approval, implementation, release, and remote publication.
7. Verify repository and external state before reporting success.
8. Preserve historical decisions through Git, versions, supersession, and ADRs.

## 3. Lifecycle

```text
Need Identified
    -> Scope and Sources Confirmed
    -> Draft Authored
    -> Author Verification
    -> Review
    -> Human Approval
    -> Downstream Implementation
    -> Conformance Verification
    -> Maintenance or Supersession
```

Stages MAY be combined for a small change, but their meanings MUST remain distinct.

## 4. Roles

| Role | Responsibility |
| --- | --- |
| Human Project Owner | Sets intent, grants final approval, resolves material ambiguity |
| Document Owner | Maintains scope, accuracy, version, status, and review coordination |
| Author | Reads sources, writes content, preserves traceability, performs author checks |
| Reviewer | Finds conflicts, omissions, risks, and non-conformance |
| Implementer | Realizes approved or explicitly accepted contracts without redefining them |
| Verifier | Produces evidence for document quality or implementation conformance |
| AI Agent | May author, review, implement, and verify within scope; cannot approve itself |

One person may hold multiple Human roles. An AI role MUST remain distinguishable from Human approval authority.

## 5. Starting a Document Change

Before editing:

1. Confirm the explicit Human request and target files.
2. Inspect Git status and current branch.
3. Confirm target files and canonical path case.
4. Read `AGENTS.md`, applicable Governance, the approved Vision, and relevant upstream documents.
5. Identify the owning layer and what is out of scope.
6. Identify current version and status.
7. Identify downstream documents, contracts, tests, and migrations that may be affected.
8. Record ambiguities that require a Human decision.

The handoff document is context, not higher authority than current repository files.

## 6. Authoring

An author MUST:

- follow `0010-DocumentationStandard.md`;
- use naming from `0020-NamingConvention.md` and `0040-Glossary.md`;
- apply `0030-VersioningPolicy.md`;
- preserve exact established paths and IDs;
- distinguish normative requirements from examples;
- preserve upstream meaning and status;
- add traceability and references;
- state non-goals to prevent layer leakage;
- address security, classification, authority, failure, and unknown external state when applicable;
- avoid implementation detail before its layer is authorized.

If an upstream source is ambiguous, the author MUST not hide the ambiguity. A narrow compatibility statement may preserve operability while an upstream correction or ADR is requested.

## 7. Completion Criteria

A document is content-complete for an agreed scope when:

- all requested sections and rules are present;
- metadata is accurate;
- the file is nonempty and coherent;
- upstream terminology and boundaries are preserved;
- links and references use canonical paths;
- obvious Markdown structural errors are absent;
- conflicts and unresolved questions are explicit;
- affected downstream work is identified;
- repository diff contains only intended changes;
- requested validation has passed or limitations are reported.

Content completion MAY be reported for a `Draft`. It MUST NOT be reported as approval.

## 8. Review

Reviewers SHOULD check, in order:

1. authority and correct layer;
2. conflict with security, Governance, or approved Vision;
3. Architecture and Aggregate boundaries;
4. Human authority and Local First behavior;
5. semantic correctness and completeness;
6. compatibility, migration, and external-state handling;
7. testability and acceptance evidence;
8. terminology, links, formatting, and editorial quality.

Review findings SHOULD cite file and section or line. A review result may be `Accept for Approval`, `Changes Required`, or `Blocked Pending Decision`. None is itself Human approval.

## 9. Approval

Approval requires an explicit Human decision bound to:

- document path and Document ID;
- exact version;
- approval scope;
- approver identity;
- date;
- conditions or exceptions;
- related ADR or migration where applicable.

After approval, metadata is updated to `Approved` only when the approval record exists. Material content change after approval creates a new Draft version. AI MUST NOT set `Approved` based only on completing, reviewing, committing, or pushing a file.

### Approval Record Template

```text
Document:
Document ID:
Version:
Decision: Approved | Rejected | Changes Required
Scope:
Approver:
Date:
Conditions:
Related ADR or issue:
```

## 10. Document-First Change Matrix

| Intended change | Required documentation action before or with code |
| --- | --- |
| Mission, principle, or non-goal | Vision change and Human approval |
| Component, layer, ownership, trust, deployment, or security boundary | Architecture change; ADR when significant |
| Aggregate, invariant, state meaning, command/Event meaning | Domain change |
| Observable behavior, policy, Port, error, acceptance | Specification change |
| Endpoint, transport, payload, authentication representation | API change |
| Framework, provider, storage, or major technical choice | ADR and affected Development/Architecture references |
| Internal refactor with no contract change | Documentation check; update only if descriptions or mappings change |
| Bug fix restoring documented behavior | Link fix and tests to existing requirement; no contract rewrite needed |

## 11. Git Branch Policy

The repository's observed documentation history includes direct commits and pushes to `main`, while earlier guidance described a blanket prohibition. The practical policy is:

- Repository and organization protection rules always control.
- Documentation-only work MAY be performed directly on `main` when the Human explicitly requests that workflow, repository policy permits it, and the exact diff and branch state are verified.
- Direct `main` permission is scoped to the requested documentation change. It does not authorize implementation, destructive Git actions, future changes, commit, or push unless those actions are also explicitly requested.
- Implementation work SHOULD use a scoped branch unless repository protection or an explicit Human-directed workflow says otherwise.
- Mixed documentation and implementation work SHOULD use the implementation branch policy.
- Protected branch operations require explicit Human authority and all required checks.
- Uncommitted Human or other-agent changes MUST be preserved.

Suggested branches:

```text
docs/<scope>
feature/<scope>
fix/<scope>
refactor/<scope>
```

This policy records branch reality without claiming that `main` is unprotected or that direct pushes are generally safe.

## 12. Commit and Push Process

Commit and push occur only when explicitly requested.

Before a requested commit:

1. inspect `git status`;
2. inspect unstaged and staged diffs;
3. verify only intended files are staged;
4. run Markdown and applicable project validation;
5. verify no secret or unintended generated content is included;
6. use a concise conventional-style subject.

Before a requested push:

1. confirm target remote and branch;
2. confirm repository protection and authorization;
3. push without force unless force is explicitly authorized and policy permits it;
4. verify the remote branch or commit after push;
5. report unknown external state if the result cannot be confirmed.

A local file write, stage, commit, or successful command invocation is not evidence of a successful remote push.

## 13. Verification

Minimum document verification includes:

- all target files exist and are nonempty;
- only intended files changed;
- metadata and status are truthful;
- headings, tables, lists, and code fences are structurally plausible;
- links and path case are checked where tooling permits;
- no obvious trailing whitespace or conflict markers exist;
- line counts or diff statistics are recorded when requested;
- Git status is reported accurately.

For implementation-linked documentation, also verify the relevant build, tests, contract tests, architecture tests, migration checks, and security tests.

## 14. Change and Supersession

- Editorial changes follow PATCH versioning.
- Compatible material changes follow MINOR versioning.
- Breaking semantic changes follow MAJOR versioning and require impact and migration analysis.
- A superseded document MUST identify its replacement.
- Historical documents MUST remain discoverable through Git or an explicit archive.
- Duplicate canonical definitions MUST be resolved by designation and references, not by silently editing unrelated malformed files.
- Deletion requires explicit scope and retention review.

## 15. Emergency Changes

An urgent security or repository-integrity change MAY precede full documentation only when delay creates greater risk.

The change MUST still:

- have explicit Human authority where available;
- minimize scope;
- preserve evidence and rollback information;
- avoid weakening mandatory controls;
- create the required documentation and ADR as soon as practical;
- receive retrospective review and approval.

Emergency process MUST NOT be used for convenience or ordinary schedule pressure.

## 16. Change Report Template

```text
Scope:
Files changed:
Current branch:
Document versions and statuses:
Upstream sources read:
Material decisions:
Verification performed:
Approval state:
Commit state:
Remote state:
Remaining risks or questions:
```

## 17. Final Checklist

- Explicit scope was followed.
- Only intended files changed.
- Canonical upstream sources were read.
- The correct document layer owns each rule.
- Human authority and Local First remain intact.
- Existing Draft documents remain Draft unless explicitly approved.
- Completion and approval are reported separately.
- Branch policy matches the change type and repository reality.
- Commit and push were not performed without request.
- External results are verified or reported as unknown.

## 18. References

- `AGENTS.md`
- `docs/00-Governance/0000-DocumentHierarchy.md`
- `docs/00-Governance/0010-DocumentationStandard.md`
- `docs/00-Governance/0020-NamingConvention.md`
- `docs/00-Governance/0030-VersioningPolicy.md`
- `docs/00-Governance/0040-Glossary.md`
- `docs/01-vision/0001-Vision.md`
- `docs/02-architecture/0290-SecurityArchitecture.md`
- `docs/04-Specification/0400-SpecificationOverview.md`
