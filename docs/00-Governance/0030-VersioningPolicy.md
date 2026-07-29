# Versioning Policy

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Versioning Policy |
| Document ID | GOV-0030 |
| Version | 1.0.0 |
| Status | Draft |
| Owner | Agent09 Maintainers |
| Authority | Document and contract versioning baseline |
| Depends On | `docs/00-Governance/0000-DocumentHierarchy.md`, `docs/00-Governance/0010-DocumentationStandard.md`, `docs/00-Governance/0020-NamingConvention.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This document defines how Agent09 versions documents, requirements, APIs, Events, capabilities, extensions, implementation releases, and migrations. Versioning communicates compatibility; it does not communicate approval or verification.

## 2. Version Form

Normative documents and public contracts use Semantic Versioning form:

```text
MAJOR.MINOR.PATCH
```

- `MAJOR` changes when meaning or compatibility breaks.
- `MINOR` changes for compatible material additions or clarifications that add requirements.
- `PATCH` changes for editorial corrections that do not change required behavior.

Initial Drafts MAY begin at `0.1.0`. Existing documents at `1.0.0` retain that version; their Draft status is not changed by the number.

## 3. Version and Status Are Independent

Examples:

- `1.0.0 Draft` means versioned content exists but is not approved.
- `1.0.0 Approved` means that exact version was explicitly approved.
- `1.1.0 Draft` after `1.0.0 Approved` means proposed compatible changes; the approved baseline remains `1.0.0` until a new approval.
- `2.0.0 Implemented` states implementation conformance but still requires an approval record if approval is claimed.

Changing status without changing content does not require a version increment, but the approval or status transition MUST be recorded. Any content change after approval requires a new version.

## 4. Document Change Classes

| Change class | Examples | Version effect |
| --- | --- | --- |
| Editorial | spelling, formatting, corrected link, no semantic effect | PATCH |
| Compatible | added explanation, optional behavior, new non-breaking example | MINOR |
| Behavioral | changed precondition, required evidence, policy outcome | MINOR if backward-compatible; otherwise MAJOR |
| Breaking | changed meaning, removed required behavior, altered authority or state semantics | MAJOR |

A change described as clarification is breaking if reasonable conforming implementations would need to change.

## 5. Approval Baselines

- Approval binds the complete document version and scope.
- Approved content MUST NOT be edited in place without incrementing its version.
- The repository MAY store only the latest file when Git history preserves prior versions, provided external consumers do not require parallel versions.
- A superseding document MUST identify the superseded document and effective version.
- Draft changes MUST NOT be presented as changing an existing approved baseline until approved.

## 6. Requirement IDs

- Requirement IDs remain stable while semantics remain compatible.
- An editorial change retains the ID.
- A compatible refinement MAY retain the ID if the original obligation remains valid.
- A materially different obligation receives a new ID or a new major contract version.
- Removed IDs MUST NOT be reused.
- Superseded requirements SHOULD identify replacements.

## 7. API and Contract Versions

Public APIs, serialized contracts, Ports consumed across separately versioned components, Events, capabilities, and extension descriptors MUST declare compatibility behavior.

A breaking change includes:

- removing or renaming a required field, operation, or semantic value;
- changing field meaning, units, ordering, or nullability;
- broadening side effects or required permission;
- weakening authorization, classification, approval, or validation;
- changing idempotency or delivery assumptions;
- changing a state transition or error category incompatibly;
- changing provider-neutral contracts to expose provider-specific types.

Adding an optional field is compatible only when older consumers can safely ignore it and default semantics are defined.

## 8. Event Versioning

- Event Type identifies semantic meaning; schema version identifies representation.
- Redelivery and replay preserve Event ID and original schema version.
- A compatible additive schema change increments MINOR.
- Removing fields, changing meaning, or changing source ownership increments MAJOR or creates a new Event Type when semantics differ.
- Producers SHOULD support an explicit migration window for active consumers.
- Consumers MUST handle duplicate delivery and MUST reject conflicting payloads for the same Event ID.
- Replay MUST NOT create new Domain authority.

## 9. Capability and Extension Versioning

Capability semantics and Tool implementation releases are versioned independently.

- Changed side-effect, permission, idempotency, cancellation, or external-state meaning is breaking.
- A Tool MAY implement multiple compatible capability versions.
- Extension descriptors MUST declare extension version, contract version, and compatible Agent09 range.
- Active Workflows and Invocations preserve the capability and implementation version selected.
- An extension upgrade MUST be validated before activation and MUST support rollback when persisted compatibility is at risk.

## 10. Implementation and Release Versions

When an implementation release process exists:

- releases SHOULD use `MAJOR.MINOR.PATCH` tags;
- tags MUST correspond to a verified commit;
- release notes MUST identify material document, contract, migration, security, and compatibility changes;
- prereleases MAY use identifiers such as `-alpha.1`, `-beta.1`, or `-rc.1`;
- build metadata MAY be appended when needed but does not change precedence;
- a Git tag MUST NOT be created or pushed without explicit Human instruction.

The current repository is documentation-stage and has no established production release baseline. This section defines future policy, not a claim that releases exist.

## 11. Migration Requirements

A breaking or persisted behavioral change MUST include, as applicable:

- affected versions and consumers;
- data and state migration;
- API/Event compatibility window;
- read/write coexistence strategy;
- rollback conditions;
- security and classification impact;
- verification and reconciliation steps;
- handling of active Workflows, Executions, Invocations, and unknown external state;
- Human approval requirements.

Migration MUST preserve provenance, immutable history, audit, and original external-operation identity.

## 12. Version Decision Template

```text
Artifact:
Current version and status:
Proposed version and status:
Change class:
Semantic change:
Affected consumers:
Compatibility:
Migration required:
Security impact:
Approval required:
Verification evidence:
```

## 13. Examples

| Change | Classification | Example next version |
| --- | --- | --- |
| Fix a broken relative link | Editorial | `1.0.1` |
| Add non-normative rationale | Editorial or Compatible | `1.0.1` or `1.1.0` |
| Add an optional query filter with defined default | Compatible | `1.1.0` |
| Require a new authorization check | Behavioral and possibly breaking | `2.0.0` unless safely additive |
| Rename `ExecutionStateBecameUnknown` | Breaking | `2.0.0` or new Event Type |
| Change Tool side effect from read-only to write | Breaking and security-sensitive | `2.0.0` |

## 14. Review Checklist

- Is status independent from version?
- Does the version reflect semantic compatibility rather than file size?
- Are requirement and Event identities stable?
- Are affected consumers and persisted state identified?
- Are migration, rollback, security, and approval explicit?
- Is any claim of implementation or release backed by evidence?

## 15. References

- `docs/00-Governance/0000-DocumentHierarchy.md`
- `docs/00-Governance/0010-DocumentationStandard.md`
- `docs/00-Governance/0020-NamingConvention.md`
- `docs/00-Governance/0050-DocumentationProcess.md`
- `docs/02-architecture/0280-ExtensionArchitecture.md`
- `docs/03-Domain/0370-EventModel.md`
- `docs/04-Specification/0400-SpecificationOverview.md`
