# Development Overview

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Development Overview |
| Document ID | DEV-0650 |
| Version | 0.1.0 |
| Status | Draft |
| Owner | Agent09 Development Maintainers |
| Authority | Development-layer classification, ownership, dependency, activation, and review baseline |
| Depends On | `AGENTS.md`; Governance `GOV-0000`, `GOV-0010`, `GOV-0020`, `GOV-0030`, `GOV-0050`; approved `docs/01-vision/0001-Vision.md`; applicable Architecture, Domain, Specification, API, and ADR documents according to their declared status |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This document classifies the Agent09 Development layer and defines how its documents govern conforming engineering practice. It establishes Development authority, scope, document ownership, authoring dependencies, activation gates, migration rules, review requirements, and downstream traceability.

The classification in this document is a **Proposed Draft pending Human approval**. It is not approved, does not approve the existing Development documents, and does not establish that source code, a solution, build automation, test projects, packages, extensions, continuous integration, or releasable software exists.

## 2. Scope

Requirement ID: `DEV-0650-SCP-001`.

This overview covers:

- the Development layer's position and authority;
- classification of the initial Development document set;
- document ownership and non-duplication rules;
- dependencies and authoring or review order;
- the current documentation-first, no-solution state;
- gates for activating implementation-dependent guidance;
- Local First, Human authority, security, and external-state requirements;
- migration from the existing legacy filenames;
- Draft, review, approval, implementation, and release distinctions;
- acceptance criteria and downstream traceability.

## 3. Non-Goals

Requirement ID: `DEV-0650-SCP-002`.

This document does not:

- redefine Vision, Architecture, Domain, Specification, API, ADR, security, or repository-governance authority;
- define product behavior, Domain meaning, Aggregate ownership, public interfaces, deployment topology, or implementation structure;
- select project or solution names, project boundaries, package layout, dependency versions, extension mechanisms, test frameworks, CI/CD products, package registries, deployment products, providers, storage products, or UI frameworks;
- authorize source bootstrap, dependency adoption, extension loading, external disclosure, publication, deployment, release, merge, commit, or push;
- claim that future commands, tests, automation, artifacts, or release destinations work;
- rename the five established Development files merely to match the numbered-file convention;
- create or authorize the proposed future documents in Section 9.

## 4. Authority and Position

### 4.1 Development Authority

Requirement ID: `DEV-0650-AUT-001`.

Development is the cross-cutting downstream practice layer defined by [`0000-DocumentHierarchy.md`](../00-Governance/0000-DocumentHierarchy.md). It consumes applicable Governance, Vision, Architecture, Domain, Specification, API, ADR, security, and implementation constraints and owns how conforming engineering work is performed and evidenced.

Development MAY define build, coding, contribution, testing, and release practices. It MUST NOT:

- alter upstream meaning, ownership, authority, trust boundaries, classification, or required behavior;
- grant approval or infer approval from authorship, review, build, test, merge, commit, deployment, or silence;
- treat an implementation, existing repository convention, or tool limitation as authority to contradict an upstream contract;
- expose provider-specific or technology-specific choices across provider-neutral boundaries;
- weaken Human authority, Local First, least privilege, evidence, audit, cancellation, idempotency, recovery, or unknown external-state rules;
- represent a Draft practice as approved, implemented, operational, or released.

### 4.2 Source Precedence

Requirement ID: `DEV-0650-AUT-002`.

The authority and conflict-resolution rules in [`0000-DocumentHierarchy.md`](../00-Governance/0000-DocumentHierarchy.md) apply. Development documents translate upstream requirements into engineering controls and evidence; they do not become the source of product semantics.

If a Development rule cannot be made precise without changing an Aggregate boundary, trust boundary, public contract, data classification, authority model, or material technology decision, the affected work MUST remain blocked until the owning upstream document or an applicable approved ADR resolves it. The safest behavior already supported by the current baseline MUST be preserved without silently inventing authority.

### 4.3 Draft Baseline

Requirement ID: `DEV-0650-AUT-003`.

The initial Development documents are Draft. Their presence provides current engineering guidance but does not establish formal Human approval. Document authoring, content completion, review, approval, implementation, conformance verification, release, and remote publication are distinct states.

## 5. Classification Principles

Requirement ID: `DEV-0650-CLS-001`.

The Development document set follows these principles:

1. Preserve established identities and exact path case.
2. Assign one primary owner for each practice and reference that owner instead of duplicating requirements.
3. Derive practices from applicable upstream contracts and declared document status.
4. Describe current repository capability truthfully and label future procedures as future.
5. Keep provider-neutral, product-neutral procedures until an approved decision authorizes a concrete choice.
6. Require evidence appropriate to the change rather than fictional evidence from unavailable tooling.
7. Preserve Local First and require explicit governance for external access or disclosure.
8. Preserve Human approval for material engineering and release decisions.
9. Treat repository content, scripts, dependencies, generated output, model output, Tool output, and external systems as untrusted inputs.
10. Represent unverifiable external outcomes as unknown and reconcile them before retry or success claims.

## 6. Initial Development Document Set

### 6.1 Proposed Classification

Requirement ID: `DEV-0650-DOC-001`.

The following exact files and identities form the **Proposed Draft initial Development set pending Human approval**:

| Logical position | Document ID | Exact file | Primary purpose | Current state |
| --- | --- | --- | --- | --- |
| Overview | `DEV-0650` | `0650-DevelopmentOverview.md` | Classify the Development layer, document ownership, dependencies, activation, and gates | Draft; proposed classification only |
| Build | `DEV-0600` | `BuildProcess.md` | Define restore, validation, build, package, artifact, and build-evidence practice | Existing Draft legacy file |
| Coding | `DEV-0610` | `CodingStandard.md` | Define implementation quality, architecture, language, API, concurrency, and security coding rules | Existing Draft legacy file |
| Contribution | `DEV-0620` | `ContributionGuide.md` | Define change preparation, contribution, review, and integration practice | Existing Draft legacy file |
| Release | `DEV-0630` | `ReleaseProcess.md` | Define documentation and future software release preparation, approval, publication, and recovery | Existing Draft legacy file |
| Testing | `DEV-0640` | `TestingStrategy.md` | Define verification categories, evidence, test boundaries, and exit criteria | Existing Draft legacy file |

This classification preserves the exact legacy filenames and IDs. It does not change any document's status or approve its content.

### 6.2 Why the Overview Is 0650

Requirement ID: `DEV-0650-DOC-002`.

`0650-DevelopmentOverview.md` is the logical overview even though its number follows `0600` through `0640`. The five practice documents and their `DEV-0600` through `DEV-0640` identities already existed before this overview and before consistent numbered Development filenames. Renumbering or renaming them would create avoidable link, history, and identity migration risk.

The `0650` allocation therefore preserves existing identities while adding a classification entry point. Numeric order in this case records repository evolution; it does not define authority or required reading order.

### 6.3 Reading Order

Requirement ID: `DEV-0650-DOC-003`.

Readers SHOULD start with this overview, then read the practice documents applicable to their change. A typical change uses this order:

```text
0650 Development Overview
    |
    +--> 0620 Contribution Guide
    +--> 0610 Coding Standard
    +--> 0600 Build Process
    +--> 0640 Testing Strategy
    `--> 0630 Release Process (when release or publication applies)
```

This is a dependency-oriented reading order, not a renumbering proposal.

## 7. Ownership and Non-Duplication

Requirement ID: `DEV-0650-OWN-001`.

| Concern | Primary Development owner | Other documents may | Other documents must not |
| --- | --- | --- | --- |
| Development classification, boundaries, document map, and activation gates | `DEV-0650` | Reference the classification and add concern-specific constraints | Create a conflicting Development hierarchy or infer approval |
| Restore, validation stages, compilation, packaging, artifact integrity, and build evidence | `DEV-0600` | State which build gates apply to a contribution, test, or release | Redefine the build sequence or claim unavailable commands work |
| Source quality, dependency direction, language usage, public code design, errors, concurrency, and secure coding | `DEV-0610` | Apply these rules in reviews, tests, and contribution checks | Redefine upstream behavior or select unauthorized technology |
| Contributor workflow, change descriptions, preservation of concurrent work, and contribution-time application of governed branch, review, and merge policy | `DEV-0620` | Add specialized author or release checklists | Redefine Governance branch, review, or merge policy; grant merge, protected-branch, publication, or approval authority |
| Test portfolio, test data, determinism, test evidence, and test-completeness criteria | `DEV-0640` | Select applicable suites and cite their evidence | Select a test technology without authorization or treat tests as approval |
| Documentation and software release types, application of governed versioning to release candidates, candidate evidence, publication, rollback, and post-release checks | `DEV-0630` | Provide build, test, security, migration, or operations evidence | Redefine Governance versioning; publish autonomously or infer release from a local artifact or Git state |
| Document format, status, naming, lifecycle, and approval record | Governance documents | Apply Governance rules and provide Development-specific checks | Redefine controlled statuses or Human approval |
| Product structure, meaning, behavior, interfaces, and significant decisions | Owning Architecture, Domain, Specification, API, or ADR document | Trace practices and evidence to those sources | Own or silently change upstream semantics |

When two Development documents touch the same concern, the primary owner in this matrix defines the common practice. The other document MUST reference it and define only its narrower application. A conflict MUST be reported and resolved under Governance rather than maintained as duplicate rules.

## 8. Dependencies and Authoring Order

### 8.1 Dependency Model

Requirement ID: `DEV-0650-ORD-001`.

Development authoring MUST follow this dependency direction:

```text
Governance + Security + Approved Vision
                    |
                    v
Applicable Architecture + Domain + Specification + API + ADR
                    |
                    v
         0650 Development classification
                    |
          +---------+---------+
          |         |         |
          v         v         v
       0610      0600      0640
          \         |         /
           \        v        /
            +----> 0620 <---+
                    |
                    v
                  0630
```

The diagram shows conceptual dependency, not a requirement to rewrite documents in that exact sequence. Existing documents MAY be reviewed in parallel, but shared requirements MUST be reconciled with their primary owner before approval.

### 8.2 Authoring and Review Sequence

Requirement ID: `DEV-0650-ORD-002`.

For a material Development change, authors and reviewers MUST:

1. Confirm the current repository state and applicable upstream status.
2. Identify the primary Development owner from Section 7.
3. Update upstream contracts first or with the Development change when behavior or boundaries change.
4. Update the primary Development owner before dependent checklists or summaries.
5. Identify activation, compatibility, migration, security, and evidence effects.
6. Review cross-document links and remove contradictory duplicate definitions.
7. Obtain explicit Human approval for each document version and scope that is to become Approved.

## 9. Proposed Future Allocations

Requirement ID: `DEV-0650-FUT-001`.

The following are only **proposed Future/Blocked candidate allocations pending Human approval**:

| Candidate | Proposed file | Potential scope | Blocked until |
| --- | --- | --- | --- |
| `DEV-0660` | `0660-SolutionStructure.md` | Physical solution and project structure, naming, ownership mapping, and dependency enforcement | A source-bootstrap scope is authorized; upstream boundaries are sufficiently stable; the concrete layout is reviewed and explicitly approved |
| `DEV-0670` | `0670-DependencyManagement.md` | Dependency selection, provenance, versioning, locking, update, vulnerability, license, and removal practice | A dependency model and repository package strategy are proposed through the applicable Specification or ADR and explicitly approved |
| `DEV-0680` | `0680-ExtensionDevelopmentGuide.md` | Development practice for approved extension contracts, isolation, permissions, compatibility, packaging, and verification | Extension contracts, trust model, lifecycle, distribution boundary, and required upstream Specifications or ADRs are explicitly approved |

These candidate names are planning labels only. They do not assign approved filenames, authorize file creation, select technologies, or make their scopes ready for implementation. If approved scope later differs materially, Governance naming and versioning rules control the allocation.

`DEV-0690` and the filename position `0690` remain unallocated. No title, Document ID, scope, or implied reservation is established for them.

## 10. Current No-Solution State

Requirement ID: `DEV-0650-STA-001`.

The repository is documentation-first. No .NET solution, source project, test project, SDK pin, dependency lock, package, or implementation is present. Separately, no implementation is approved. No extension package, CI implementation, executable artifact, or software release destination is present. Therefore:

- documentation review, metadata, links, consistency, traceability, and scoped-diff inspection are the current applicable engineering evidence;
- future command examples in Development documents are intended baselines, not verified current commands;
- source, test, package, or automation structure MUST NOT be invented merely to make Development guidance appear implemented;
- absent tooling MUST be reported as unavailable, not treated as passed, skipped without explanation, or replaced with fabricated output;
- documentation completion MUST NOT be described as software build, test, implementation, or release completion.

## 11. Activation Gates

### 11.1 Source Bootstrap Gate

Requirement ID: `DEV-0650-ACT-001`.

Implementation-dependent Development guidance becomes actionable only after an explicitly authorized source-bootstrap change:

- traces the physical structure to applicable Architecture, Domain, and Specification boundaries;
- defines the solution and project layout without changing logical ownership;
- defines the command-line build and test entry points;
- records material technology and dependency decisions in the applicable Specification or ADR;
- establishes nullable, compiler, formatter, analyzer, deterministic-build, and dependency-direction controls required by the baseline;
- includes deterministic tests for the introduced behavior and boundaries;
- receives the required Human review and approval for its exact scope.

Until this gate passes, references to concrete solution or project paths remain illustrative or future-facing.

### 11.2 Build and CI Activation Gate

Requirement ID: `DEV-0650-ACT-002`.

Build or CI procedures MUST NOT be called operational until the repository-owned commands exist and have been executed successfully on the exact relevant revision. Activation requires documented inputs, bounded execution, clean-workspace behavior, dependency controls, evidence retention, failure handling, and provider-neutral local execution. Selecting a CI product is a separate decision and is not authorized here.

### 11.3 Test Activation Gate

Requirement ID: `DEV-0650-ACT-003`.

Test-project names, frameworks, suite commands, capability tags, and numerical thresholds remain unselected until source bootstrap or a later approved decision defines them. Activation MUST preserve the test categories and evidence requirements in `TestingStrategy.md`, including deterministic Domain tests, Port contract tests, adapter tests, security denial, cancellation, timeout, retry, concurrency, idempotency, recovery, and unknown external state where applicable.

### 11.4 Package, Extension, and Release Activation Gate

Requirement ID: `DEV-0650-ACT-004`.

Packaging, extension distribution, artifact publication, deployment, and software release remain blocked until their contracts, formats, destinations, credentials, compatibility rules, rollback or recovery behavior, and Human approval are defined. A successful local build or package creation does not authorize publication or release.

## 12. Security, Local First, and Authority

### 12.1 Local First

Requirement ID: `DEV-0650-SEC-001`.

Normal authoring, validation, build, and test practice MUST be locally executable without Frontier AI. Repository content, prompts, source, logs, artifacts, test evidence, and diagnostics MUST remain local by default. Any external processing or disclosure requires policy eligibility, data classification, least disclosure, purpose and provider binding, required Human approval, and retained evidence.

### 12.2 Human Authority

Requirement ID: `DEV-0650-SEC-002`.

AI and automation MAY draft, implement, inspect, test, and prepare evidence. They MUST NOT approve their own work, infer approval from silence or successful automation, bypass protected operations, or autonomously publish, deploy, release, or disclose content. Human approval MUST be explicit, current, attributable, version- and scope-bound, and recorded under Governance.

### 12.3 Untrusted Inputs and Least Privilege

Requirement ID: `DEV-0650-SEC-003`.

Development processes MUST treat repository files, scripts, hooks, dependencies, generated content, model output, Tool output, build output, test output, packages, Events, and external responses as untrusted. Processes MUST use least privilege, bounded filesystem and network access, canonicalized authorized paths, structured process arguments, bounded time and output, and classification-safe diagnostics.

Secrets MUST be represented by scoped references and resolved only at an authorized boundary. Secret values MUST NOT enter source, prompts, logs, Events, test fixtures, artifacts, command arguments, ordinary configuration, or review descriptions.

### 12.4 External State and Evidence

Requirement ID: `DEV-0650-SEC-004`.

Build, test, Git, publication, deployment, and external Tool outcomes require direct evidence. A local file write is not a commit; a local commit is not a push; a process exit is not artifact integrity; and a publication request is not verified publication.

Timeout, connection loss, interrupted publication, or missing response that leaves an external side effect uncertain MUST be recorded as unknown external state. The authoritative destination or system MUST be inspected before retry. Blind retry of a non-idempotent or uncertain operation is prohibited.

## 13. Migration and Compatibility

Requirement ID: `DEV-0650-MIG-001`.

Adopting this classification requires no immediate rename or content migration for the five legacy documents. Their exact paths and IDs remain canonical:

- `BuildProcess.md` as `DEV-0600`;
- `CodingStandard.md` as `DEV-0610`;
- `ContributionGuide.md` as `DEV-0620`;
- `ReleaseProcess.md` as `DEV-0630`;
- `TestingStrategy.md` as `DEV-0640`.

Future maintenance SHOULD add references to this overview when each legacy document receives a material update, but such updates MUST be scoped and MUST NOT be performed solely to create cosmetic consistency. Existing links remain valid.

A future rename, split, merge, or reallocation requires impact analysis for links, IDs, history, downstream references, approval records, automation, and external consumers. It MUST use explicit migration and supersession rather than silent replacement. `DEV-0600` through `DEV-0650` MUST NOT be reused for different semantics.

## 14. Review and Approval Gates

### 14.1 Author Verification Gate

Requirement ID: `DEV-0650-GAT-001`.

Before a Development document moves from Draft to Review, its owner MUST verify:

- metadata, status, ID, filename, and path case are truthful;
- applicable canonical upstream sources and their statuses are identified;
- the document remains within Development authority;
- its requirements do not duplicate or conflict with another primary owner;
- current and future procedures are clearly distinguished;
- no unavailable solution, command, test, package, extension, CI capability, or release is claimed;
- Local First, Human authority, classification, secrets, least privilege, and external-state uncertainty are addressed;
- compatibility, migration, rollback or recovery, and downstream effects are identified where applicable;
- links, headings, tables, lists, and requirement IDs are structurally valid;
- acceptance evidence and known verification gaps are reported;
- the scoped Git diff contains only intended changes.

### 14.2 Cross-Layer Review Gate

Requirement ID: `DEV-0650-GAT-002`.

Architecture review is required for changes to layer direction, ownership, trust boundaries, deployment boundaries, or provider neutrality. Security review is required for changes involving authorization, approval, secrets, classification, external disclosure, executable inputs, dependencies, network access, destructive operations, publication, or recovery. The applicable Domain, Specification, API, data, operations, or release owner MUST review changes within their authority.

### 14.3 Human Approval Gate

Requirement ID: `DEV-0650-GAT-003`.

Only an authorized Human may approve a specific Development document version and scope. The approval record MUST identify the document, Document ID, version, decision, scope, approver, date, conditions, and related ADR or issue where applicable. Approval of this overview does not automatically approve `DEV-0600` through `DEV-0640` or any future allocation.

### 14.4 Implementation and Release Gate

Requirement ID: `DEV-0650-GAT-004`.

An approved Development practice is not implemented merely because it is documented. Implementation requires repository evidence that the applicable controls exist and pass. Release additionally requires the exact candidate, artifacts, tests, security evidence, compatibility and migration evidence, rollback or recovery readiness, publication authorization, and destination verification required by `ReleaseProcess.md`.

## 15. Acceptance Criteria

Requirement ID: `DEV-0650-ACC-001`.

This overview is content-complete for its Draft scope when:

1. It states that the classification is a Proposed Draft pending Human approval.
2. Development authority and its cross-cutting downstream position are explicit.
3. Scope and non-goals prevent Development from redefining upstream meaning or selecting unauthorized technology.
4. The exact initial files and IDs `DEV-0600` through `DEV-0650` are preserved.
5. The later `0650` overview number is explained without renaming legacy files.
6. One primary owner is identified for build, coding, contribution, testing, release, and classification concerns.
7. Dependency and authoring or review order are defined without changing authority order.
8. The no-solution state and currently applicable documentation evidence are explicit.
9. Source, build or CI, test, package, extension, and release activation gates are defined without selecting their technologies.
10. `DEV-0660` / `0660-SolutionStructure.md`, `DEV-0670` / `0670-DependencyManagement.md`, and `DEV-0680` / `0680-ExtensionDevelopmentGuide.md` are only proposed Future/Blocked candidates pending Human approval.
11. `DEV-0690` and `0690` remain unallocated.
12. Security, Local First, Human authority, secrets, least privilege, evidence, and unknown external-state rules are explicit.
13. Migration preserves legacy paths and requires explicit compatibility treatment for future structural changes.
14. Author review, cross-layer review, Human approval, implementation, and release gates remain distinct.
15. Downstream documents and evidence obligations are traceable.
16. No solution, project, package, extension, CI, test, provider, storage, UI, deployment, or release technology is selected.

## 16. Downstream Traceability

Requirement ID: `DEV-0650-TRC-001`.

| Downstream area | Required use of this overview |
| --- | --- |
| `BuildProcess.md` | Own build stages and evidence while preserving activation and no-solution truthfulness. |
| `CodingStandard.md` | Own source quality and architecture-conformance practice without redefining upstream contracts. |
| `ContributionGuide.md` | Apply classification, ownership, current-state validation, and Human review gates to contributions. |
| `TestingStrategy.md` | Own test categories and evidence while deferring technology selection until authorized activation. |
| `ReleaseProcess.md` | Keep documentation and software release states distinct and require verified external publication state. |
| Future source bootstrap | Satisfy Section 11 before claiming implementation-dependent Development guidance is active. |
| Future Development documents | Remain blocked until the applicable candidate allocation, scope, dependencies, and exact version receive Human approval. |
| Architecture, Domain, Specification, API, and ADR maintenance | Identify Development practices and evidence affected by upstream change without delegating semantic ownership. |
| Implementation and tests | Trace controls and evidence to both the owning upstream requirement and the applicable Development practice. |
| Review and release records | Distinguish authorship, verification, approval, implementation, release, and remote publication. |

A downstream document or implementation is non-conforming if it changes upstream semantics through Development guidance, claims unavailable capabilities, treats automation as approval, bypasses Local First or security controls, or reports unresolved external state as success or confirmed failure.

## 17. References

### 17.1 Governance and Vision

- [`AGENTS.md`](../../AGENTS.md)
- [`0000-DocumentHierarchy.md`](../00-Governance/0000-DocumentHierarchy.md)
- [`0010-DocumentationStandard.md`](../00-Governance/0010-DocumentationStandard.md)
- [`0020-NamingConvention.md`](../00-Governance/0020-NamingConvention.md)
- [`0030-VersioningPolicy.md`](../00-Governance/0030-VersioningPolicy.md)
- [`0050-DocumentationProcess.md`](../00-Governance/0050-DocumentationProcess.md)
- [`0001-Vision.md`](../01-vision/0001-Vision.md)

### 17.2 Architecture and Specification

- [`0200-ArchitectureOverview.md`](../02-architecture/0200-ArchitectureOverview.md)
- [`0250-LayerArchitecture.md`](../02-architecture/0250-LayerArchitecture.md)
- [`0270-DeploymentArchitecture.md`](../02-architecture/0270-DeploymentArchitecture.md)
- [`0280-ExtensionArchitecture.md`](../02-architecture/0280-ExtensionArchitecture.md)
- [`0290-SecurityArchitecture.md`](../02-architecture/0290-SecurityArchitecture.md)
- [`0300-DomainOverview.md`](../03-Domain/0300-DomainOverview.md)
- [`0400-SpecificationOverview.md`](../04-Specification/0400-SpecificationOverview.md)
- [`0500-APIOverview.md`](../05-API/0500-APIOverview.md)

### 17.3 Development and ADR

- [`BuildProcess.md`](BuildProcess.md)
- [`CodingStandard.md`](CodingStandard.md)
- [`ContributionGuide.md`](ContributionGuide.md)
- [`ReleaseProcess.md`](ReleaseProcess.md)
- [`TestingStrategy.md`](TestingStrategy.md)
- [`ADR-0001.md`](../07-ADR/ADR-0001.md)
- [`ADR-0002.md`](../07-ADR/ADR-0002.md)
