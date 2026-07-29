# Agent09

Agent09 is an Engineering Operating System for AI-assisted software development. It organizes Human intent as Tasks, prepares governed Context, uses Local First AI reasoning, creates execution plans, coordinates Workflows, executes approved Steps through isolated Tools, validates evidence, and preserves engineering Knowledge.

The project is documentation-first. The repository currently defines the intended system through Vision, Architecture, Domain, and early Specification documents; a production implementation is not yet established in this repository.

## Core Principles

- **Human authority:** Humans define intent, approve significant actions, and accept outcomes. AI does not approve itself.
- **Local First:** Local models and local data processing are the default. Frontier AI is an explicit, governed escalation path.
- **Document before code:** Documentation defines the intended behavior; implementation must satisfy it.
- **Architecture first:** Components, ownership, Ports, and dependency direction are defined before technology choices.
- **Task-centered engineering:** Tasks preserve intent; Workflows coordinate approved plans; Executions perform individual Steps.
- **Evidence over assertion:** Build, test, Git, Tool, and external results must be verified.
- **Knowledge preservation:** Memory is non-authoritative working context; Knowledge is governed, versioned, and provenance-preserving.

## Current Status

As of 2026-07-30, Agent09 has authored the initial documentation baseline through Specification `0470` and a Draft API classification in `0500-APIOverview.md`. Git status and remote publication MUST be verified from the repository rather than inferred from this summary.

| Layer | Repository state | Approval state |
| --- | --- | --- |
| Governance | Initial `0000`-`0050` set authored | Draft; review and approval pending |
| Vision | `docs/01-vision/0001-Vision.md` is canonical; `0100-Vision.md` is a Superseded compatibility document | Canonical Vision Approved; compatibility document Superseded |
| Architecture | Canonical `0200`-`0290` set contains authored content | Draft |
| Domain | `0300`-`0370` set authored and present | Draft |
| Specification | `0400`-`0470` authored: overview, Task, Workflow, Execution, Tool, Agent, Knowledge, and Event | Draft |
| API | `0500-APIOverview.md` defines a proposed Draft classification; `0510`-`0580` are proposed and `0590` is Future/Blocked | Draft; classification approval pending |
| Implementation | No established source implementation currently present | Not started |
| Development | Legacy `DEV-0600`-`DEV-0640` guidance and `DEV-0650` classification contain authored content | Draft; classification approval pending |
| ADR | `ADR-0001` and `ADR-0002` are retrospective proposed decision records | Draft |

"Authored" or "complete" means the intended document content exists and has been checked as a deliverable. It does not mean `Approved`, `Implemented`, or `Released`. Document metadata is the source for approval status.

The current documentation frontier is API and Development classification review. Presence or content completion does not approve Draft API, Specification, ADR, Governance, Architecture, or Development documents, and an untracked file is not part of committed history.

## Documentation Map

```text
AGENTS.md                         Repository instructions for AI/coding agents
docs/
|-- 00-Governance/                Documentation and repository governance
|-- 01-vision/                    Project purpose and principles
|-- 02-architecture/              System structure and boundaries
|-- 03-Domain/                    Domain meaning, ownership, and invariants
|-- 04-Specification/             Implementation-ready behavioral contracts
|-- 05-API/                       Draft API classification; contract documents proposed
|-- 06-Development/               Build, coding, testing, and release guidance
`-- 07-ADR/                       Architecture Decision Records
```

Start with:

1. [`AGENTS.md`](AGENTS.md) for repository operating rules.
2. [`0000-DocumentHierarchy.md`](docs/00-Governance/0000-DocumentHierarchy.md) for authority and precedence.
3. [`0001-Vision.md`](docs/01-vision/0001-Vision.md) for the approved project direction.
4. [`0210-SystemContext.md`](docs/02-architecture/0210-SystemContext.md) and [`0250-LayerArchitecture.md`](docs/02-architecture/0250-LayerArchitecture.md) for boundaries.
5. [`0300-DomainOverview.md`](docs/03-Domain/0300-DomainOverview.md) for ubiquitous language and Aggregate ownership.
6. [`0400-SpecificationOverview.md`](docs/04-Specification/0400-SpecificationOverview.md) for Specification conventions.

Canonical Architecture documents are under `docs/02-architecture/`. The files `docs/00-Governance/0210-SystemContext.md` and `0220-ComponentModel.md` are malformed duplicates and are not the canonical Architecture sources. Historical files under `docs/02-architecture/old/` are non-current unless an active document explicitly references them.

## System Model

```text
Human Intent
    -> Task Manager
    -> Context Manager
    -> Reasoning Engine
    -> Planner
    -> Workflow Engine
    -> Execution Engine
    -> Tool Host
    -> Tool / External System
    -> Result and Evidence
    -> Memory or Knowledge Candidate
    -> Human Review
```

The sequence is conceptual, not mandatory for every request. Read-only queries may use fewer components. Privileged or externally visible changes require the applicable approval and security boundaries.

## Architectural Boundaries

- Task expresses what outcome is required; it does not execute Tools.
- Context prepares bounded, classified, provenance-preserving information.
- Reasoning is the exclusive core boundary for model selection and invocation.
- Planning defines a capability-oriented plan; it does not execute it.
- Workflow owns Step coordination and acceptance of Execution results.
- Execution owns Attempts, timeout, cancellation, retry, recovery, and unknown external state.
- Tool Host owns Tool registration, resolution, lifecycle, and invocation boundaries.
- Tools provide concrete capabilities and do not call one another directly.
- Events communicate facts and never grant permission.
- Human authority remains final, subject to mandatory security constraints.

## Technology Direction

The implementation baseline is C# 12 on .NET 8. The architecture is provider-neutral and storage-neutral. Local AI runtimes, Frontier providers, persistence products, UI frameworks, and external SDKs must remain behind defined Ports and adapters and require the appropriate Specification or ADR before adoption.

## Contributing

Read [`AGENTS.md`](AGENTS.md) and [`0050-DocumentationProcess.md`](docs/00-Governance/0050-DocumentationProcess.md) before making changes.

- Preserve exact path case and existing document IDs.
- Update upstream contracts before implementation when behavior changes.
- Keep Draft documents marked Draft until explicit Human approval is recorded.
- Use scoped branches for implementation work by default.
- Direct `main` documentation work is allowed only when explicitly requested, permitted, and verified.
- Do not commit or push unless explicitly requested.
- Verify the changed scope and report evidence, not assumptions.

## License

No license file is currently present. Do not assume redistribution or usage rights beyond the repository owner's explicit grant.
