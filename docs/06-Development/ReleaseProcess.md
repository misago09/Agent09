# Release Process

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Release Process |
| Document ID | DEV-0630 |
| Version | 1.1.0 |
| Status | Draft |
| Owner | Agent09 Engineering Team |
| Authority | Repository release preparation and evidence practice; versioning and document lifecycle follow GOV-0030 and GOV-0050 |
| Depends On | `AGENTS.md`, `docs/00-Governance/0030-VersioningPolicy.md`, `docs/00-Governance/0050-DocumentationProcess.md`; approved `docs/01-vision/0001-Vision.md`; current Draft Governance `0000`-`0050`, Architecture and Security `0200`-`0290`, Domain `0300`-`0370`, Specification `0400`-`0470`, and ADR `ADR-0001`-`ADR-0002` baselines |
| Related | `0650-DevelopmentOverview.md`, `BuildProcess.md`, `ContributionGuide.md`, `TestingStrategy.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This document defines controlled releases for both Agent09 documentation and future Agent09 software. It establishes versioning, approval, evidence, artifacts, promotion, rollback, and traceability without selecting a repository host, CI system, package registry, signing service, or deployment vendor.

## 2. Current State

Agent09 currently has a documentation baseline. No .NET solution, source project, test project, or executable artifact is currently present in the repository, and no implementation is approved. Documentation releases can occur now. Software release stages and commands are a future baseline and MUST NOT be represented as operational until source, build, package, and deployment definitions exist and are approved.

## 3. Scope and Non-Goals

This process covers document-set baselines, software packages and executables, release candidates, approvals, release evidence, publication, rollback, and post-release verification.

It does not define a specific CI/CD product, hosting platform, artifact repository, deployment topology, service-level objective, or branch name. It records required approval evidence but does not grant approval authority, authorize automatic production deployment, or authorize external disclosure.

## 4. Release Principles

* A release MUST correspond to one immutable source revision and one approved version.
* A Human MUST make the final release decision. AI and automation may prepare evidence but MUST NOT approve or publish autonomously.
* Documentation, implementation, tests, migration, and operations guidance MUST agree at release time.
* Build once and promote the same verified artifacts; rebuilding separately for each environment is prohibited unless outputs are proven equivalent and the exception is documented.
* Local validation is the default. Frontier AI is not required for release and MUST NOT receive release content without governed disclosure.
* Release credentials MUST be isolated from untrusted change validation and scoped to the destination and operation.
* A release without a credible rollback or forward-recovery path MUST identify and receive explicit approval for that risk.

## 5. Semantic Versioning

GOV-0030 owns repository versioning policy, and GOV-0050 owns document lifecycle and change control. This process applies those policies to release preparation. Agent09 software and versioned public contracts use `MAJOR.MINOR.PATCH` Semantic Versioning:

* `MAJOR` changes when an approved release introduces incompatible public contract, persisted-data, extension-contract, operational, or required behavior changes.
* `MINOR` changes when backward-compatible capability is added.
* `PATCH` changes when backward-compatible defects, security issues, or documentation inaccuracies are corrected.

Pre-release identifiers such as `-alpha`, `-beta`, or `-rc.N` MAY identify unstable candidates. Build metadata MAY identify evidence but MUST NOT replace the source revision. Version numbers MUST NOT be reused after publication.

Zero-major versions MAY evolve rapidly, but breaking changes MUST still be declared and migrated; `0.x` is not permission for silent incompatibility.

## 6. Documentation Versioning and Releases

Each controlled document retains its own metadata version and status. Document versions use Semantic Versioning by meaning:

* Major: authority, meaning, required behavior, hierarchy, or compatibility changes incompatibly.
* Minor: compatible requirements or substantial guidance is added.
* Patch: clarification, correction, formatting, or link repair without changed meaning.

A documentation release is a coherent approved snapshot of authoritative documents at an immutable revision. It MUST include:

1. Reviewed metadata, status, dependencies, and relative links.
2. Identified changed meaning and affected downstream documents.
3. Updated traceability and ADRs where required.
4. A release note or change record listing added, changed, deprecated, superseded, and unresolved items.
5. Human approval from document owners or delegated authorities.

Draft documents MAY be included for visibility but MUST be clearly identified and MUST NOT be represented as approved implementation authority.

## 7. Software Release Types

| Type | Purpose | Minimum expectation |
| --- | --- | --- |
| Development build | Internal verification | Traceable revision; no stability claim |
| Preview | Early Human evaluation | Explicit limitations and no production claim |
| Release candidate | Exact promotion candidate | Complete build, test, security, migration, and rollback evidence |
| General release | Approved supported baseline | Final Human approvals and verified publication |
| Patch or security release | Narrow correction | Scoped change, regression evidence, expedited but not omitted controls |
| Documentation-only release | Controlled knowledge baseline | Document review, metadata, traceability, and approval |

## 8. Release Readiness

A release candidate MUST satisfy all applicable conditions:

* Scope, version, source revision, supported targets, and known limitations are frozen and recorded.
* Upstream documents, Specifications, APIs, ADRs, implementation, and acceptance tests are synchronized.
* The clean future workflow in `BuildProcess.md` passes when software exists.
* Required suites in `TestingStrategy.md` pass on the candidate revision and artifact.
* Dependency, vulnerability, license, provenance, and secret checks have no unaccepted release-blocking findings.
* Data migration, compatibility, backup, restore, downgrade, and mixed-version behavior are tested where applicable.
* Operational configuration, health, observability, and support guidance are complete.
* Release notes explain user-visible changes, breaking changes, security impact, migration, deprecations, and rollback.
* Every exception has owner, rationale, risk, compensating controls, approval, and expiry.

## 9. Approval Model

This section identifies approval evidence required for release readiness; it does not create approver authority. Approval roles and decisions remain governed by applicable Governance, repository protection, organization policy, and explicit authorized Human decisions.

At minimum, a general software release requires current Human approval from the release owner and an independent engineering reviewer. The following additional approvals are required when applicable:

* Architecture owner for boundary, ownership, deployment, or compatibility changes.
* Security owner for trust, authorization, secret, disclosure, dependency-risk, or vulnerability changes.
* Domain or Specification owner for changed behavior or meaning.
* Data owner for migration, retention, restore, or irreversible data changes.
* Operations owner for deployment, observability, backup, and rollback readiness.
* Documentation owners for a controlled documentation release.

One Human MAY hold multiple roles if governance permits, but self-approval MUST NOT be the only evidence for a general release. Material candidate changes invalidate affected approvals and require a new candidate.

## 10. Future Software Release Procedure

After a solution and releasable projects exist:

1. Select the approved version and immutable source revision.
2. Start from a clean, isolated workspace using the pinned SDK and locked dependencies.
3. Run documentation, formatting, analysis, architecture, Release build, and all required tests.
4. Build packages and publish outputs using the expected commands in `BuildProcess.md`.
5. Generate the release manifest, dependency inventory, provenance, checksums, test evidence, and release notes.
6. Validate package contents and install or start the artifacts in a clean representative environment.
7. Exercise smoke, acceptance, migration, backup, restore, upgrade, and rollback checks as applicable.
8. Obtain required Human approvals for the exact candidate digest set.
9. Publish to the approved destination using least-privilege release credentials.
10. Verify destination version, digests, signatures where used, availability, and release notes.
11. Create the immutable release reference only after authoritative publication state is known.
12. Monitor defined health and rollback signals during the observation period.

Network loss during publication creates unknown state. The releaser MUST inspect the authoritative destination before retrying to prevent duplicate or conflicting publication.

## 11. Release Artifacts and Evidence

A software release MUST retain, as applicable:

* Packages, executables, symbols, and required configuration schemas or templates.
* Release manifest with version, source revision, target, files, sizes, and cryptographic digests.
* Dependency inventory or software bill of materials.
* Build environment and pinned toolchain identity.
* Machine-readable and Human-readable test results.
* Security and dependency review results, with approved exceptions.
* Provenance or attestation sufficient to connect artifact to source and build.
* Release notes, migration instructions, compatibility statement, and rollback runbook.
* Approval identities, timestamps, scope, and candidate digests.

Artifacts MUST exclude source credentials, secret values, local settings, caches, unrelated logs, test data, and unapproved sensitive content. Signing, if adopted, MUST protect keys and bind signatures to exact digests.

A documentation release MUST retain the immutable source reference, document inventory and versions, statuses, change record, link/validation evidence, and approvals.

## 12. Security Release Handling

Security releases follow the same integrity and Human-approval rules, with information and timing restricted to need-to-know when necessary. Controls MAY be expedited but MUST NOT be silently skipped. Release notes MAY delay exploit details, but the private record MUST retain threat, affected versions, remediation, tests, disclosure decision, and residual risk.

Compromised credentials, dependency provenance, signing material, or release destinations MUST stop publication until trust is restored.

## 13. Rollout and Compatibility

Rollout MUST use bounded stages appropriate to the deployment model and expose version, readiness, and failure evidence. New releases MUST default safely when optional providers or external services are unavailable. Local First operation and Human approval boundaries MUST remain effective during mixed-version operation.

Contract and data changes MUST define backward, forward, and extension compatibility. Destructive or irreversible migration MUST require explicit approval, verified backup, restore test, and forward-recovery plan.

## 14. Rollback

Every software release candidate MUST define:

1. Rollback triggers and authorized decision maker.
2. Last known-good artifact version and verified digests.
3. Configuration and secret-reference compatibility.
4. Data backup, restore, and migration reversal or forward-repair procedure.
5. External side effects that cannot be reversed.
6. Traffic, worker, Tool, and provider quiescence requirements.
7. Verification tests after rollback.
8. Audit and communication requirements.

Rollback MUST use previously approved immutable artifacts, not an unreviewed rebuild. If data downgrade is unsafe, the release MUST stop affected writes and use an approved forward fix or restore path. Audit evidence MUST be preserved.

Documentation rollback is normally a new corrective document release that restores prior meaning while retaining history and supersession traceability. Published history MUST NOT be silently rewritten.

## 15. Post-Release Actions

The release owner MUST verify health, version, core Local operation, approval enforcement, audit availability, and critical workflows. Defects and incidents MUST link back to the release. Lessons that change engineering knowledge MUST update documentation or an ADR. Temporary exceptions MUST be tracked to closure.

## 16. Traceability

Upstream, each release MUST identify the governing GOV-0030 version decision, GOV-0050 lifecycle evidence, approved or explicitly accepted product contracts, applicable Architecture and Domain ownership, Specifications, APIs, ADRs, and authorized Human decisions.

Downstream, immutable release records, artifact manifests, publication records, rollout evidence, rollback evidence, and corrective releases MUST preserve those links and bind them to the exact candidate. The deployment topology, when defined, remains an Architecture and operations concern rather than a release-process definition.

The release record MUST connect:

```text
Release version -> source revision -> requirements and ADRs -> build evidence
                -> test evidence -> artifact digests -> approvals
                -> publication destination -> rollout/rollback evidence
```

No release claim is complete if any required link is missing or points to a different candidate.

## 17. Release Checklist

* [ ] Release type, scope, version, revision, and supported targets are recorded.
* [ ] Documentation and implementation agree; drafts are clearly labeled.
* [ ] Required build, test, architecture, security, and dependency gates pass.
* [ ] Release artifacts are complete, minimal, scanned, and digest-verified.
* [ ] Manifest, dependency inventory, provenance, and release notes exist.
* [ ] Compatibility, migration, backup, restore, and rollback are verified.
* [ ] Local First, Human authority, provider neutrality, and audit remain intact.
* [ ] Exceptions and known risks have explicit owners and approvals.
* [ ] Required independent Human approvals bind to the exact candidate.
* [ ] Publication and destination state are authoritatively verified.
* [ ] Post-release health and rollback signals are monitored.
* [ ] Release evidence is retained and traceable.

## 18. Semantic Ownership and Boundaries

This document owns release preparation, evidence assembly, candidate integrity, publication verification, and rollback evidence. GOV-0030 owns versioning policy, GOV-0050 owns document lifecycle, authorized Humans own approval, and Architecture owns deployment topology. This process MUST apply those decisions without redefining or granting them.

## 19. References

* `AGENTS.md`
* `docs/00-Governance/0000-DocumentHierarchy.md`
* `docs/00-Governance/0010-DocumentationStandard.md`
* `docs/00-Governance/0030-VersioningPolicy.md`
* `docs/00-Governance/0050-DocumentationProcess.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/06-Development/0650-DevelopmentOverview.md`
* `docs/07-ADR/ADR-0001.md`
* `docs/07-ADR/ADR-0002.md`
