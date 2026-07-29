# Build Process

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Build Process |
| Document ID | DEV-0600 |
| Version | 1.1.0 |
| Status | Draft |
| Owner | Agent09 Engineering Team |
| Authority | Repository build process and build-evidence practice; subordinate to Governance and upstream product contracts |
| Depends On | `AGENTS.md`, `docs/00-Governance/0000-DocumentHierarchy.md`, `docs/00-Governance/0050-DocumentationProcess.md`, `docs/01-vision/0001-Vision.md`, canonical Architecture `0200`-`0290`, Domain `0300`-`0370`, and Specification `0400`-`0470` baselines, `docs/07-ADR/ADR-0001.md`, `docs/07-ADR/ADR-0002.md` |
| Related | `0650-DevelopmentOverview.md`, `CodingStandard.md`, `ContributionGuide.md`, `TestingStrategy.md`, `ReleaseProcess.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This document defines how Agent09 changes are restored, validated, built, tested, packaged, and evidenced. The process is intended to produce repeatable results without coupling Agent09 to a particular continuous-integration provider or external service.

Normative words `MUST`, `MUST NOT`, `SHOULD`, and `MAY` express requirement strength.

## 2. Current Repository State

Agent09 is currently documentation-first. At the time of this version, no .NET solution, source project, test project, SDK pin, dependency lock, or executable release artifact is present in the repository, and no implementation is approved. Therefore:

* Documentation validation and review are the current build-equivalent quality gates.
* The commands in section 6 define the expected future baseline; they are not claims that those commands work today.
* Contributors MUST NOT add placeholder source structure merely to make this document appear implemented.
* The first source bootstrap change MUST define the physical project layout from approved Architecture and Specification documents and record material technology choices in ADRs.

## 3. Scope

This process covers documentation checks, .NET dependency restore, formatting, compilation, automated tests, packaging, artifact integrity, CI evidence, and build-failure handling.

It does not define the Build Tool or build Capability as a Domain concept, define deployment topology, select a CI vendor, select package registries, authorize production deployment, or replace acceptance and release approval. Domain meaning and observable Tool behavior remain owned by the applicable Domain and Specification documents.

## 4. Build Principles

1. Documentation and approved contracts precede implementation.
2. One revision plus declared inputs MUST produce equivalent outputs, except for documented non-deterministic metadata.
3. Builds MUST be possible locally without a Frontier AI provider.
4. Normal validation MUST NOT disclose repository content to external AI services.
5. Domain and Application compilation MUST remain independent of provider SDK availability at runtime.
6. Build success requires expected artifacts and test evidence, not only a zero process exit code.
7. CI MUST execute repository-owned commands rather than hide required logic exclusively in vendor configuration.
8. A Human retains authority to approve architecture, security exceptions, and releases.

## 5. Toolchain Baseline

When source code is introduced, the repository MUST:

* Target .NET 8 and use C# 12 unless an approved ADR changes the baseline.
* Pin an accepted .NET 8 SDK feature band in `global.json`.
* Commit solution and project files and centrally govern shared compiler/build settings where practical.
* Pin direct dependency versions and use deterministic dependency resolution.
* Commit dependency lock files when supported by the selected project model.
* Treat compiler warnings as errors for repository-owned production code.
* Enable nullable reference types and deterministic builds.
* Avoid requiring an IDE; the command-line build MUST be authoritative.

Exact project names and the package strategy belong to the source-bootstrap change. Until then, `Agent09.sln` below is the expected conventional solution path, not an existing file.

## 6. Future Local Command Baseline

After the solution exists, a clean validation SHOULD be executable from the repository root with the pinned SDK:

```powershell
dotnet --info
dotnet restore Agent09.sln --locked-mode
dotnet format Agent09.sln --verify-no-changes --no-restore
dotnet build Agent09.sln --configuration Release --no-restore
dotnet test Agent09.sln --configuration Release --no-build
```

If locked restore is not yet supported, the bootstrap change MUST document the temporary restore command and the tracked work required to enable locking.

Release packaging, once packageable projects exist, SHOULD use explicit project paths and a clean output directory:

```powershell
dotnet pack <packable-project.csproj> --configuration Release --no-build --output artifacts/packages
dotnet publish <host-project.csproj> --configuration Release --no-build --output artifacts/publish
```

Angle-bracket values are placeholders. They MUST NOT be pasted into automation unchanged.

## 7. Build Stages

### 7.1 Checkout and Input Inspection

The build MUST record the source revision, requested configuration, SDK version, operating system, architecture, and relevant non-secret feature flags. It MUST fail if required tracked inputs are missing or generated files are unexpectedly dirty after validation.

### 7.2 Documentation Validation

Current and future pipelines MUST validate changed Markdown for non-empty content, valid internal references where tooling exists, required metadata, unique stable identifiers, and consistency with higher-authority documents. Documentation-only changes do not require fictional software-build evidence, but they MUST pass applicable documentation checks and review.

### 7.3 Restore

Restore MUST use approved package sources, locked versions where available, and no credentials embedded in source or command arguments. Unexpected lock-file changes MUST fail validation. New or updated dependencies MUST receive security, provenance, license, and necessity review.

### 7.4 Format and Static Analysis

Formatting MUST be verified without modifying the CI workspace. Compiler analyzers and architecture checks MUST run with repository configuration. Suppressions MUST be narrow, justified in code or configuration, and reviewable.

### 7.5 Compile

Release configuration is the merge baseline. All production projects MUST compile, warnings governed as errors MUST fail the build, and generated output MUST remain outside source directories unless explicitly tracked by policy.

### 7.6 Test

Required suites are defined in `TestingStrategy.md`. Tests MUST be run from already built binaries where practical, report failures clearly, and produce machine-readable evidence. A retry MUST NOT turn a flaky first failure into an unqualified pass.

### 7.7 Package and Publish

Packaging occurs only for release candidates or when package behavior is under test. Packages MUST derive version information from the approved release version, include required notices and metadata, and exclude secrets, local configuration, test credentials, caches, and unrelated source files.

### 7.8 Artifact Verification

Every releasable artifact MUST have a recorded name, version, target runtime, source revision, byte size, and cryptographic digest. Expected files MUST be inspected before promotion. Where practical, a second clean build SHOULD verify reproducibility.

## 8. CI Expectations

Every proposed change MUST receive independent automated validation appropriate to its scope. The provider-neutral pipeline MUST include:

1. Repository and secret-safety checks.
2. Documentation validation.
3. Pinned SDK verification when source exists.
4. Locked restore and dependency checks when projects exist.
5. Format, static analysis, and architecture checks.
6. Release compilation.
7. Required test suites, with coverage and test reports retained as evidence where configured.
8. Package construction and integrity checks for release candidates.

CI MUST start from a clean workspace, use least-privilege credentials, redact secrets, bound execution time and output, and avoid unapproved network access. Privileged publishing MUST be separated from untrusted change validation and require release approval.

## 9. Security and Local First

* Build scripts and repository hooks MUST be treated as executable, untrusted inputs during review.
* Secrets MUST be resolved from an approved secret mechanism and MUST NOT appear in source, artifacts, logs, test results, or command-line arguments.
* Normal builds MUST work without AI credentials and SHOULD work without network access after approved dependencies are available locally.
* Tests that contact external providers MUST be explicitly selected, isolated, minimized, and approved; they MUST NOT be part of an implicit fallback.
* Build processes MUST have bounded workspace, filesystem, process, network, time, and output access.
* Dependency and artifact provenance MUST be retained for releases.

## 10. Failure, Recovery, and Rollback

A failed stage MUST stop dependent stages. The pipeline MUST preserve the first failure, relevant diagnostics, correlation to the revision, and partial-artifact status. Unknown publication state MUST be verified against the authoritative artifact destination before retry.

Build rollback means selecting and rebuilding a previously approved revision with its original pinned inputs. It MUST NOT mean editing generated binaries or silently downgrading dependencies. Published release rollback follows `ReleaseProcess.md`; a failed build alone does not authorize a deployment change.

## 11. Traceability

Upstream, this process derives constraints from Governance, the approved Vision, canonical Architecture and Domain ownership, Specifications, and applicable ADRs. Build configuration MUST preserve those contracts and MUST NOT redefine Build Tool behavior.

Downstream, repository build scripts, CI configuration, source-bootstrap files, build records, artifact manifests, and release evidence MUST cite this process and the requirements they verify. Build evidence MUST identify the source revision and applicable requirement, Specification, ADR, or change request. Release evidence MUST additionally identify test results, approvals, artifact digests, dependency inventory, known exceptions, and release version. A requirement that cannot be linked to a test or justified manual verification is not release-ready.

## 12. Change Checklist

Before proposing a build-related change, verify:

* [ ] Current-state documentation is not presented as implemented tooling.
* [ ] Architecture and provider-neutral boundaries remain intact.
* [ ] SDK and dependencies are pinned or the exception is documented.
* [ ] The clean command-line workflow is updated and tested when it exists.
* [ ] Documentation, analysis, build, and required tests pass.
* [ ] No secret or sensitive content is present in logs or artifacts.
* [ ] Artifact contents and digests are verified when packaging applies.
* [ ] Failure and rollback behavior is documented.
* [ ] Traceability and required approvals are recorded.

## 13. Semantic Ownership and Boundaries

This document owns the repository method for producing and recording build evidence. It does not own Build Tool Domain meaning, Capability semantics, expected product behavior, release approval, publication authority, or deployment topology. Those concerns remain with their canonical Domain, Specification, Governance, Architecture, and Human approval sources.

## 14. References

* `AGENTS.md`
* `docs/00-Governance/0000-DocumentHierarchy.md`
* `docs/00-Governance/0010-DocumentationStandard.md`
* `docs/00-Governance/0030-VersioningPolicy.md`
* `docs/00-Governance/0050-DocumentationProcess.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/04-Specification/0440-ToolSpecification.md`
* `docs/06-Development/0650-DevelopmentOverview.md`
* `docs/07-ADR/ADR-0001.md`
* `docs/07-ADR/ADR-0002.md`
