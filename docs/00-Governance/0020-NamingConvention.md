# Naming Convention

---

## Document Metadata

| Field | Value |
| --- | --- |
| Document | Naming Convention |
| Document ID | GOV-0020 |
| Version | 1.1.0 |
| Status | Draft |
| Owner | Agent09 Maintainers |
| Authority | Repository naming baseline |
| Depends On | `docs/00-Governance/0000-DocumentHierarchy.md`, `docs/00-Governance/0010-DocumentationStandard.md` |
| Last Updated | 2026-07-30 |

---

## 1. Purpose

This document defines naming rules for documents, identifiers, branches, commits, C# symbols, Domain concepts, and external contracts. Existing canonical names and exact path case are preserved even when they predate these rules.

## 2. General Rules

- Names MUST communicate Domain meaning rather than implementation accident.
- The canonical term in `0040-Glossary.md` and detailed Domain documents MUST be reused.
- Unexplained abbreviations, overloaded terms, and synonyms for established concepts SHOULD be avoided.
- Names MUST NOT imply authority, success, approval, or certainty that the object does not have.
- Provider and framework names MUST remain outside provider-neutral Core names.
- Existing paths, IDs, published Event Types, and public contracts MUST NOT be renamed only for stylistic consistency.

## 3. Repository Paths

Path case is significant and MUST be preserved.

Current canonical directories include:

```text
docs/00-Governance/
docs/01-vision/
docs/02-architecture/
docs/03-Domain/
docs/04-Specification/
docs/05-API/
docs/06-Development/
docs/07-ADR/
```

Do not normalize `vision`, `architecture`, `Domain`, or `Specification` casing without a separately approved migration. Historical files under `old/` and known malformed duplicates are not naming precedents.

## 4. Document Numbers and Files

The established number ranges are:

| Range | Layer | Example |
| --- | --- | --- |
| `0000`-`0099` | Governance and foundational documents | `0010-DocumentationStandard.md` |
| `0100`-`0199` | Vision and strategy | Existing approved exception: `0001-Vision.md` |
| `0200`-`0299` | Architecture | `0250-LayerArchitecture.md` |
| `0300`-`0399` | Domain | `0330-ExecutionModel.md` |
| `0400`-`0499` | Specification | `0430-ExecutionSpecification.md` |
| `0500`-`0599` | API | Current Draft: `0500-APIOverview.md` |
| `0600`-`0699` | Development | Existing legacy identities, the current Draft allocation, and proposed candidates in Section 4.1 |
| `ADR-NNNN` | Architecture decisions | `ADR-0001.md` |

Rules:

- Numbered files use four digits, a hyphen, and a concise PascalCase title: `NNNN-Title.md`.
- Existing unnumbered Development filenames MAY remain unchanged.
- Document numbers SHOULD advance in increments of ten to permit insertion.
- A number MUST be unique within its document set.
- The approved `docs/01-vision/0001-Vision.md` is an established exception and MUST NOT be renamed merely to fit the range.
- A document's filename and Document ID SHOULD remain stable across compatible revisions.

### 4.1 Development Legacy Identity Map

The existing Development documents have stable `DEV` identities even though their filenames predate the numbered-file convention. These legacy files MUST NOT be renamed merely to add their number.

| Number and Document ID | Filename | State |
| --- | --- | --- |
| `0600`, `DEV-0600` | `BuildProcess.md` | Existing legacy filename |
| `0610`, `DEV-0610` | `CodingStandard.md` | Existing legacy filename |
| `0620`, `DEV-0620` | `ContributionGuide.md` | Existing legacy filename |
| `0630`, `DEV-0630` | `ReleaseProcess.md` | Existing legacy filename |
| `0640`, `DEV-0640` | `TestingStrategy.md` | Existing legacy filename |
| `0650`, `DEV-0650` | `0650-DevelopmentOverview.md` | Current Draft allocation |
| `0660`, `DEV-0660` | No filename assigned | Proposed Future/Blocked candidate allocation pending Human approval |
| `0670`, `DEV-0670` | No filename assigned | Proposed Future/Blocked candidate allocation pending Human approval |
| `0680`, `DEV-0680` | No filename assigned | Proposed Future/Blocked candidate allocation pending Human approval |
| `0690` | No filename or Document ID assigned | Unallocated |

The proposed `0660`-`0680` entries are candidate allocations only, not governed or assigned allocations. They require an applicable upstream need and explicit Human approval before assignment or document creation. `0690` remains available for a later governed allocation.

## 5. Document IDs

| Layer | Prefix | Example |
| --- | --- | --- |
| Governance | `GOV` | `GOV-0030` |
| Architecture | `ARC` | `ARC-0290` |
| Domain | `DOM` | `DOM-0360` |
| Specification | `SPEC` | `SPEC-0410` |
| API | `API` | `API-0500` |
| Development | `DEV` | `DEV-0650` |
| ADR | `ADR` | `ADR-0002` |

The document number and ID numeric portion SHOULD match. Existing documents without IDs need not be retrofitted outside an approved scope.

Requirement IDs SHOULD follow:

```text
<document-id>-<category>-<sequence>
```

Examples:

```text
SPEC-0410-CMD-001
SPEC-0420-POL-003
SPEC-0430-REC-004
```

Once referenced downstream, a requirement ID MUST NOT be reused for different semantics.

## 6. Ubiquitous Language and Capitalization

Capitalize named Agent09 concepts when referring to their defined Domain meaning:

- Human
- Task
- Context Package
- Reasoning Operation
- Execution Plan
- Workflow and Workflow Step
- Execution and Execution Attempt
- Capability
- Tool and Tool Invocation
- Event and Domain Event
- Memory
- Knowledge and Knowledge Candidate
- Artifact
- Port
- Local First
- Frontier

Use lowercase for ordinary-language meanings. For example, "the Human approved the Plan" uses Domain terms; "the process uses local storage" does not make storage a named Aggregate.

## 7. Domain Names

- Aggregate roots, Entities, and Value Objects use singular nouns: `Task`, `Workflow`, `ExecutionAttempt`.
- Commands use imperative verb phrases: `CreateTask`, `StartWorkflow`, `RequestExecutionCancellation`.
- Queries use question or retrieval semantics: `GetTask`, `SearchTasks`, `GetReadySteps`.
- Events use completed-fact, normally past-tense semantics: `TaskCreated`, `WorkflowCompleted`, `ExecutionStateBecameUnknown`.
- Policies use the governed decision plus `Policy`: `ExecutionRetryPolicy`.
- Ports describe required capabilities, not adapters or vendors: `ArtifactStorePort`, `ModelProviderPort`.
- Adapters MAY include provider or technology identity outside Core: `GitHubRepositoryAdapter`.

Commands MUST NOT be named like Events, and Events MUST NOT imply commands. A Capability ID does not grant permission.

## 8. Capability and Extension IDs

Capability IDs use stable lowercase dot-separated semantics:

```text
repository.inspect
repository.commit
build.compile
test.execute
screen.capture
image.compare
```

Extension and Tool family IDs use a reverse-scope lowercase dot form where needed:

```text
agent09.tool.git
agent09.provider.local.llamacpp
agent09.agent.security-review
```

These examples are illustrative, not automatic registration or technology approval.

## 9. C# Names

For C# 12/.NET 8 code:

- namespaces, types, records, enums, methods, properties, and public constants use `PascalCase`;
- parameters and local variables use `camelCase`;
- private instance fields use `_camelCase`;
- interfaces use `I` plus `PascalCase` where the codebase uses interface abstraction, such as `ITaskRepository`;
- asynchronous methods use the `Async` suffix when they return `Task`, `Task<T>`, `ValueTask`, or `ValueTask<T>`, except language or framework conventions that clearly establish otherwise;
- cancellation parameters use `cancellationToken`;
- generic type parameters use meaningful `T`-prefixed names when more than `T` is needed;
- test names SHOULD describe behavior and condition consistently within the selected test framework.

Do not encode layer names into every type when namespace and project boundaries already make ownership clear.

## 10. Branch Names

Implementation branches SHOULD use:

```text
feature/<short-scope>
fix/<short-scope>
refactor/<short-scope>
test/<short-scope>
docs/<short-scope>
chore/<short-scope>
```

Use lowercase ASCII and hyphens in `<short-scope>`. A milestone branch MAY be used for a coordinated milestone when explicitly chosen. Direct documentation work on `main` follows `0050-DocumentationProcess.md` and is not a branch naming exception for implementation.

## 11. Commit Subjects

Use a concise conventional-style subject:

```text
<type>: <imperative summary>
```

Allowed baseline types include `docs`, `feat`, `fix`, `refactor`, `test`, `build`, `ci`, `chore`, `perf`, `security`, and `revert`.

Examples:

```text
docs: define documentation governance
feat: add task readiness policy
fix: preserve unknown execution state
test: cover duplicate workflow dispatch
```

The subject MUST NOT claim verification, approval, release, or remote publication that did not occur.

## 12. Forbidden Naming Patterns

Avoid:

- `Manager` for a type with no clear ownership or coordination responsibility;
- `Helper`, `Utils`, `Common`, or `Misc` as catch-all boundaries;
- `Data`, `Info`, or `Object` when a Domain noun exists;
- provider names in Domain types;
- `Success` for unvalidated candidate output;
- `Approved` for AI recommendations or mere review readiness;
- `Knowledge` for Memory, summaries, indexes, or unvalidated model output;
- `Event` for commands or permissions;
- `Retry` for continuation of the same Attempt when the Domain requires a new Attempt.

## 13. Review Checklist

- Does the name use canonical Domain language?
- Does it preserve exact path case and established identity?
- Does it identify ownership and behavior without leaking technology?
- Does command/query/Event grammar match semantics?
- Could the name falsely imply authority, completion, or certainty?
- Would a rename break a published contract or downstream reference?

## 14. References

- `docs/00-Governance/0000-DocumentHierarchy.md`
- `docs/00-Governance/0010-DocumentationStandard.md`
- `docs/00-Governance/0030-VersioningPolicy.md`
- `docs/00-Governance/0040-Glossary.md`
- `docs/03-Domain/0300-DomainOverview.md`
- `docs/03-Domain/0370-EventModel.md`
